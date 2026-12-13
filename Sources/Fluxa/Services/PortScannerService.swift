import Darwin
import FluxaCore
import Foundation
import Observation

// MARK: - PortScannerService

/// Lists the current user's TCP LISTEN sockets via libproc and stops the owning process on request.
///
/// Scanning only runs while the Open Ports window is visible (`setWindowVisible(_:)`), so a closed
/// window costs nothing. Without root, libproc only reports processes owned by the current user,
/// which is exactly the scope we want: never offer a Stop that cannot work.
@Observable
@MainActor
final class PortScannerService {

    // MARK: - Observable State

    /// Latest scan, deduplicated and sorted by port.
    private(set) var ports: [ListeningPort] = []

    /// True once one scan has finished, so the UI can tell "not scanned yet" from "nothing listening".
    private(set) var hasScanned = false

    /// Short inline message for a failed Stop; cleared on the next successful action or scan start.
    private(set) var errorMessage: String?

    // MARK: - Private

    private var loopTask: Task<Void, Never>?
    private static let refreshInterval: Duration = .seconds(3)

    // MARK: - Visibility

    /// Starts the 3-second refresh loop (with one immediate scan) while the window is visible and
    /// cancels it when hidden.
    func setWindowVisible(_ visible: Bool) {
        loopTask?.cancel()
        loopTask = nil
        guard visible else { return }
        loopTask = Task { [weak self] in
            while !Task.isCancelled {
                await self?.refresh()
                try? await Task.sleep(for: Self.refreshInterval)
            }
        }
    }

    /// Runs one scan off the main actor and publishes the result.
    func refresh() async {
        let scanned = await Task.detached(priority: .utility) { Self.scan() }.value
        guard !Task.isCancelled else { return }
        ports = ListeningPortFormatting.sorted(ListeningPortFormatting.dedupe(scanned))
        hasScanned = true
    }

    // MARK: - Stop

    /// Re-verifies that `target` still listens on its port, then sends SIGTERM and escalates to
    /// SIGKILL after 2 s. Refuses pid <= 1, Fluxa's own pid, and pids absent from the fresh scan.
    func stop(_ target: ListeningPort) async {
        errorMessage = nil
        let pid = target.pid
        guard pid > 1, pid != getpid() else {
            errorMessage = "That process can't be stopped from Fluxa."
            return
        }

        // Guards against PID reuse between render and click.
        await refresh()
        guard ports.contains(where: { $0.pid == pid && $0.port == target.port }) else { return }

        if kill(pid, SIGTERM) != 0 {
            errorMessage = Self.killFailureMessage(errno: errno, name: target.processName)
            await refresh()
            return
        }

        let deadline = ContinuousClock.now + .seconds(2)
        while Self.isAlive(pid), ContinuousClock.now < deadline {
            try? await Task.sleep(for: .milliseconds(100))
        }
        if Self.isAlive(pid), kill(pid, SIGKILL) != 0, errno != ESRCH {
            errorMessage = Self.killFailureMessage(errno: errno, name: target.processName)
        }
        await refresh()
    }

    // MARK: - Helpers

    private nonisolated static func isAlive(_ pid: Int32) -> Bool {
        kill(pid, 0) == 0 || errno == EPERM
    }

    private nonisolated static func killFailureMessage(errno code: Int32, name: String) -> String {
        switch code {
        case EPERM: return "Not allowed to stop \(name)."
        case ESRCH: return "\(name) already exited."
        default: return "Could not stop \(name) (error \(code))."
        }
    }

    // MARK: - Scan (libproc)

    /// Enumerates every pid, then each socket fd, keeping TCP sockets in LISTEN state.
    private nonisolated static func scan() -> [ListeningPort] {
        var results: [ListeningPort] = []
        for pid in allPids() where pid > 0 {
            let sockets = listeningSockets(pid: pid)
            guard !sockets.isEmpty else { continue }
            let name = processName(pid: pid)
            let argv = commandLine(pid: pid)
            let command = argv.isEmpty ? name : argv.joined(separator: " ")
            let cwd = workingDirectory(pid: pid)
            for socket in sockets {
                results.append(ListeningPort(
                    port: socket.port,
                    pid: pid,
                    processName: name,
                    exposure: socket.exposure,
                    command: command,
                    workingDirectory: cwd
                ))
            }
        }
        return results
    }

    private nonisolated static func allPids() -> [Int32] {
        let bytes = proc_listpids(UInt32(PROC_ALL_PIDS), 0, nil, 0)
        guard bytes > 0 else { return [] }
        var pids = [Int32](repeating: 0, count: Int(bytes) / MemoryLayout<Int32>.stride + 16)
        let written = proc_listpids(UInt32(PROC_ALL_PIDS), 0, &pids, Int32(pids.count * MemoryLayout<Int32>.stride))
        guard written > 0 else { return [] }
        return Array(pids.prefix(Int(written) / MemoryLayout<Int32>.stride))
    }

    private nonisolated static func listeningSockets(pid: Int32) -> [(port: UInt16, exposure: ListeningPort.Exposure)] {
        let size = proc_pidinfo(pid, PROC_PIDLISTFDS, 0, nil, 0)
        guard size > 0 else { return [] }
        let stride = MemoryLayout<proc_fdinfo>.stride
        var fds = [proc_fdinfo](repeating: proc_fdinfo(), count: Int(size) / stride + 8)
        let got = proc_pidinfo(pid, PROC_PIDLISTFDS, 0, &fds, Int32(fds.count * stride))
        guard got > 0 else { return [] }

        var found: [(port: UInt16, exposure: ListeningPort.Exposure)] = []
        for fd in fds.prefix(Int(got) / stride) where fd.proc_fdtype == UInt32(PROX_FDTYPE_SOCKET) {
            var info = socket_fdinfo()
            let read = proc_pidfdinfo(
                pid, fd.proc_fd, PROC_PIDFDSOCKETINFO, &info, Int32(MemoryLayout<socket_fdinfo>.size)
            )
            guard read == Int32(MemoryLayout<socket_fdinfo>.size),
                  info.psi.soi_kind == Int32(SOCKINFO_TCP),
                  info.psi.soi_proto.pri_tcp.tcpsi_state == Int32(TSI_S_LISTEN) else { continue }

            let ini = info.psi.soi_proto.pri_tcp.tcpsi_ini
            let port = UInt16(bigEndian: UInt16(truncatingIfNeeded: ini.insi_lport))
            guard port != 0 else { continue }
            found.append((port, exposure(of: ini)))
        }
        return found
    }

    private nonisolated static func exposure(of ini: in_sockinfo) -> ListeningPort.Exposure {
        if ini.insi_vflag & UInt8(INI_IPV6) != 0 {
            let words = withUnsafeBytes(of: ini.insi_laddr.ina_6) { Array($0) }
            if words.allSatisfy({ $0 == 0 }) { return .allInterfaces }
            let loopback = [UInt8](repeating: 0, count: 15) + [1]
            return words == loopback ? .loopback : .specific
        }
        let addr = UInt32(bigEndian: ini.insi_laddr.ina_46.i46a_addr4.s_addr)
        if addr == 0 { return .allInterfaces }
        return (addr >> 24) == 127 ? .loopback : .specific
    }

    private nonisolated static func processName(pid: Int32) -> String {
        var buffer = [CChar](repeating: 0, count: 256)
        let length = proc_name(pid, &buffer, UInt32(buffer.count))
        return length > 0 ? String(cString: buffer) : "pid \(pid)"
    }

    /// argv via `KERN_PROCARGS2`: argc (Int32), exec path, NUL padding, then argc strings.
    /// Empty when unreadable (EPERM) so the caller falls back to the process name.
    private nonisolated static func commandLine(pid: Int32) -> [String] {
        var mib: [Int32] = [CTL_KERN, KERN_PROCARGS2, pid]
        var size = 0
        guard sysctl(&mib, 3, nil, &size, nil, 0) == 0, size > MemoryLayout<Int32>.size else { return [] }
        var data = [UInt8](repeating: 0, count: size)
        guard sysctl(&mib, 3, &data, &size, nil, 0) == 0, size > MemoryLayout<Int32>.size else { return [] }

        let argc = Int(data.withUnsafeBytes { $0.loadUnaligned(as: Int32.self) })
        var index = MemoryLayout<Int32>.size
        while index < size, data[index] != 0 { index += 1 }      // skip exec path
        while index < size, data[index] == 0 { index += 1 }      // skip NUL padding

        var args: [String] = []
        while index < size, args.count < min(argc, 64) {
            var end = index
            while end < size, data[end] != 0 { end += 1 }
            args.append(String(decoding: data[index..<end], as: UTF8.self))
            index = end + 1
        }
        return args
    }

    private nonisolated static func workingDirectory(pid: Int32) -> String? {
        var info = proc_vnodepathinfo()
        let size = Int32(MemoryLayout<proc_vnodepathinfo>.size)
        guard proc_pidinfo(pid, PROC_PIDVNODEPATHINFO, 0, &info, size) == size else { return nil }
        let path = withUnsafePointer(to: info.pvi_cdir.vip_path) {
            $0.withMemoryRebound(to: CChar.self, capacity: Int(MAXPATHLEN)) { String(cString: $0) }
        }
        return path.isEmpty ? nil : path
    }
}
