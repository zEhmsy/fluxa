import Foundation

// MARK: - ListeningPort

/// A TCP LISTEN socket owned by the current user: which port, which process, and where it is
/// reachable from. Pure value type — no AppKit, no libproc; the scanner builds these and
/// `ListeningPortFormatting` shapes them for display.
package struct ListeningPort: Identifiable, Equatable, Sendable {

    /// Where the listener accepts connections from, derived from the bound address.
    package enum Exposure: Sendable {
        /// Bound to `127.0.0.1` or `::1` — only this machine can reach it.
        case loopback
        /// Bound to `INADDR_ANY` / `in6addr_any` — every interface can reach it.
        case allInterfaces
        /// Bound to one concrete host address.
        case specific
    }

    /// Coarse category of the listening process, used for row icons and filter chips.
    package enum Kind: Sendable {
        case webServer
        case database
        case development
        case system
        case other
    }

    package let port: UInt16
    package let pid: Int32
    package let processName: String
    package let exposure: Exposure
    /// Full command line (argv joined by spaces); falls back to `processName` when unreadable.
    package let command: String
    package let workingDirectory: String?

    /// Coarse category derived from the process name.
    package var kind: Kind {
        ListeningPortFormatting.kind(forProcessName: processName)
    }

    /// `pid:port` — unique per row after deduplication.
    package var id: String { "\(pid):\(port)" }

    package init(
        port: UInt16,
        pid: Int32,
        processName: String,
        exposure: Exposure,
        command: String,
        workingDirectory: String? = nil
    ) {
        self.port = port
        self.pid = pid
        self.processName = processName
        self.exposure = exposure
        self.command = command
        self.workingDirectory = workingDirectory
    }
}
