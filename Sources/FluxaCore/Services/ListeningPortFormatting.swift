import Foundation

// MARK: - ListeningPortFormatting

/// Pure shaping functions for `ListeningPort` lists: collapse IPv4/IPv6 duplicates, order rows,
/// filter them by search text, and classify a process name into a coarse kind.
package enum ListeningPortFormatting {

    /// Collapses rows that differ only by address family: the same pid listening on the same
    /// port over both IPv4 and IPv6 becomes a single row whose exposure is the wider of the two.
    /// Different pids on the same port stay separate. First occurrence wins for the row payload
    /// (name/command/cwd); only the exposure is merged.
    package static func dedupe(_ ports: [ListeningPort]) -> [ListeningPort] {
        var seen: [String: Int] = [:]   // "pid:port" -> index into result
        var result: [ListeningPort] = []
        result.reserveCapacity(ports.count)
        for port in ports {
            if let index = seen[port.id] {
                let merged = ListeningPort(
                    port: port.port,
                    pid: port.pid,
                    processName: result[index].processName,
                    exposure: wider(result[index].exposure, port.exposure),
                    command: result[index].command,
                    workingDirectory: result[index].workingDirectory
                )
                result[index] = merged
            } else {
                seen[port.id] = result.count
                result.append(port)
            }
        }
        return result
    }

    /// Ranks one exposure above the other; `.allInterfaces` is the widest, `.specific` beats
    /// `.loopback` (a concrete address is more reachable than localhost-only).
    private static func wider(_ lhs: ListeningPort.Exposure, _ rhs: ListeningPort.Exposure) -> ListeningPort.Exposure {
        let rank: (ListeningPort.Exposure) -> Int = { exposure in
            switch exposure {
            case .loopback: return 0
            case .specific: return 1
            case .allInterfaces: return 2
            }
        }
        return rank(lhs) >= rank(rhs) ? lhs : rhs
    }

    /// Orders rows by port ascending, ties broken by pid ascending.
    package static func sorted(_ ports: [ListeningPort]) -> [ListeningPort] {
        ports.sorted { lhs, rhs in
            if lhs.port != rhs.port { return lhs.port < rhs.port }
            return lhs.pid < rhs.pid
        }
    }

    /// Keeps rows whose port contains the query digits or whose process name contains it
    /// case-insensitively. An empty (or whitespace-only) query keeps everything.
    package static func filter(_ ports: [ListeningPort], query: String) -> [ListeningPort] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return ports }
        let needle = trimmed.lowercased()
        return ports.filter { port in
            port.processName.lowercased().contains(needle)
                || String(port.port).contains(needle)
        }
    }

    /// Classifies a process name into a coarse kind by case-insensitive substring match.
    /// The lists are deliberately short — they drive row icons and filter chips, not accounting.
    package static func kind(forProcessName name: String) -> ListeningPort.Kind {
        let lower = name.lowercased()
        if containsAny(lower, in: webServerNames) { return .webServer }
        if containsAny(lower, in: databaseNames) { return .database }
        if containsAny(lower, in: developmentNames) { return .development }
        if containsAny(lower, in: systemNames) { return .system }
        return .other
    }

    // MARK: - Kind name lists

    private static let webServerNames = [
        "nginx", "httpd", "caddy", "apache", "traefik", "lighttpd", "haproxy",
    ]

    private static let databaseNames = [
        "postgres", "mysql", "mariadb", "redis", "mongo", "cassandra", "cockroach",
    ]

    private static let developmentNames = [
        "node", "python", "ruby", "vite", "next", "deno", "bun", "rails", "php",
        "java", "dotnet", "uvicorn", "gunicorn", "flask", "django",
    ]

    private static let systemNames = [
        "launchd", "rapportd", "sharingd", "airplay", "controlcenter", "remoted",
    ]

    private static func containsAny(_ name: String, in candidates: [String]) -> Bool {
        candidates.contains { name.contains($0) }
    }
}
