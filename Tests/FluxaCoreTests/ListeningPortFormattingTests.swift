import Foundation
import Testing
@testable import FluxaCore

@Suite("ListeningPortFormatting")
struct ListeningPortFormattingTests {
    private func make(
        port: UInt16,
        pid: Int32,
        name: String,
        exposure: ListeningPort.Exposure
    ) -> ListeningPort {
        ListeningPort(
            port: port,
            pid: pid,
            processName: name,
            exposure: exposure,
            command: name
        )
    }

    // MARK: - dedupe

    @Test("Same pid and port over loopback and all interfaces collapse to one allInterfaces row")
    func dedupeMergesLoopbackWithAllInterfaces() throws {
        let ports = [
            make(port: 8080, pid: 42, name: "node", exposure: .loopback),
            make(port: 8080, pid: 42, name: "node", exposure: .allInterfaces),
        ]

        let result = ListeningPortFormatting.dedupe(ports)

        #expect(result.count == 1)
        let row = try #require(result.first)
        #expect(row.port == 8080)
        #expect(row.pid == 42)
        #expect(row.processName == "node")
        #expect(row.exposure == .allInterfaces)
    }

    @Test("Merge keeps the wider exposure regardless of input order")
    func dedupeMergeOrderIndependent() throws {
        let ports = [
            make(port: 8080, pid: 42, name: "node", exposure: .allInterfaces),
            make(port: 8080, pid: 42, name: "node", exposure: .loopback),
        ]

        let result = ListeningPortFormatting.dedupe(ports)

        #expect(result.count == 1)
        #expect(result.first?.exposure == .allInterfaces)
    }

    @Test("Loopback plus specific collapses to the specific exposure")
    func dedupePrefersSpecificOverLoopback() throws {
        let ports = [
            make(port: 5432, pid: 7, name: "postgres", exposure: .loopback),
            make(port: 5432, pid: 7, name: "postgres", exposure: .specific),
        ]

        let result = ListeningPortFormatting.dedupe(ports)

        #expect(result.count == 1)
        #expect(result.first?.exposure == .specific)
    }

    @Test("Different pids on the same port stay separate")
    func dedupeKeepsDifferentPids() throws {
        let ports = [
            make(port: 3000, pid: 100, name: "node", exposure: .loopback),
            make(port: 3000, pid: 200, name: "node", exposure: .loopback),
        ]

        let result = ListeningPortFormatting.dedupe(ports)

        #expect(result.count == 2)
        #expect(result.map(\.pid) == [100, 200])
    }

    @Test("Different ports for the same pid stay separate")
    func dedupeKeepsDifferentPorts() throws {
        let ports = [
            make(port: 3000, pid: 100, name: "node", exposure: .loopback),
            make(port: 3001, pid: 100, name: "node", exposure: .loopback),
        ]

        let result = ListeningPortFormatting.dedupe(ports)

        #expect(result.count == 2)
        #expect(result.map(\.port) == [3000, 3001])
    }

    @Test("Dedupe preserves first occurrence payload and row order")
    func dedupePreservesFirstOccurrencePayload() throws {
        let ports = [
            make(port: 8080, pid: 42, name: "node", exposure: .loopback),
            make(port: 9090, pid: 51, name: "nginx", exposure: .loopback),
            make(port: 8080, pid: 42, name: "node", exposure: .allInterfaces),
        ]

        let result = ListeningPortFormatting.dedupe(ports)

        #expect(result.count == 2)
        #expect(result.map(\.port) == [8080, 9090])
        #expect(result.first?.command == "node")
        #expect(result.first?.exposure == .allInterfaces)
    }

    @Test("Dedupe of an empty list is empty")
    func dedupeEmpty() {
        #expect(ListeningPortFormatting.dedupe([]).isEmpty)
    }

    // MARK: - sorted

    @Test("Sorted orders by port ascending")
    func sortedByPortAscending() throws {
        let ports = [
            make(port: 5432, pid: 7, name: "postgres", exposure: .loopback),
            make(port: 3000, pid: 100, name: "node", exposure: .loopback),
            make(port: 80, pid: 1, name: "nginx", exposure: .loopback),
        ]

        let result = ListeningPortFormatting.sorted(ports)

        #expect(result.map(\.port) == [80, 3000, 5432])
    }

    @Test("Sorted breaks port ties by pid ascending")
    func sortedBreaksTiesByPid() throws {
        let ports = [
            make(port: 3000, pid: 200, name: "node", exposure: .loopback),
            make(port: 3000, pid: 100, name: "node", exposure: .loopback),
            make(port: 3000, pid: 150, name: "node", exposure: .loopback),
        ]

        let result = ListeningPortFormatting.sorted(ports)

        #expect(result.map(\.pid) == [100, 150, 200])
    }

    @Test("Sorted leaves an empty list empty")
    func sortedEmpty() {
        #expect(ListeningPortFormatting.sorted([]).isEmpty)
    }

    // MARK: - kind(forProcessName:)

    @Test("Kind classifies known process names case-insensitively")
    func kindClassification() throws {
        #expect(ListeningPortFormatting.kind(forProcessName: "nginx") == .webServer)
        #expect(ListeningPortFormatting.kind(forProcessName: "Postgres") == .database)
        #expect(ListeningPortFormatting.kind(forProcessName: "node") == .development)
        #expect(ListeningPortFormatting.kind(forProcessName: "launchd") == .system)
        #expect(ListeningPortFormatting.kind(forProcessName: "foo") == .other)
    }

    @Test("Kind falls back to other for empty and unknown names")
    func kindFallback() throws {
        #expect(ListeningPortFormatting.kind(forProcessName: "") == .other)
        #expect(ListeningPortFormatting.kind(forProcessName: "FINDER") == .other)
    }

    // MARK: - filter

    @Test("Filter matches port digits as a substring")
    func filterByPortSubstring() throws {
        let ports = [
            make(port: 3000, pid: 100, name: "node", exposure: .loopback),
            make(port: 3001, pid: 101, name: "node", exposure: .loopback),
            make(port: 8080, pid: 200, name: "nginx", exposure: .loopback),
        ]

        let result = ListeningPortFormatting.filter(ports, query: "300")

        #expect(result.map(\.port) == [3000, 3001])
    }

    @Test("Filter matches process names case-insensitively")
    func filterByProcessNameCaseInsensitive() throws {
        let ports = [
            make(port: 3000, pid: 100, name: "node", exposure: .loopback),
            make(port: 8080, pid: 200, name: "nginx", exposure: .loopback),
        ]

        let result = ListeningPortFormatting.filter(ports, query: "NODE")

        #expect(result.map(\.processName) == ["node"])
        #expect(result.map(\.port) == [3000])
    }

    @Test("Empty and whitespace-only queries keep everything")
    func filterEmptyQueryKeepsAll() throws {
        let ports = [
            make(port: 3000, pid: 100, name: "node", exposure: .loopback),
            make(port: 8080, pid: 200, name: "nginx", exposure: .loopback),
        ]

        #expect(ListeningPortFormatting.filter(ports, query: "").count == 2)
        #expect(ListeningPortFormatting.filter(ports, query: "   ").count == 2)
    }

    @Test("A query matching nothing returns an empty list")
    func filterNoMatch() throws {
        let ports = [
            make(port: 3000, pid: 100, name: "node", exposure: .loopback),
            make(port: 8080, pid: 200, name: "nginx", exposure: .loopback),
        ]

        #expect(ListeningPortFormatting.filter(ports, query: "zzz").isEmpty)
    }

    @Test("Filtering an empty list stays empty")
    func filterEmptyInput() {
        #expect(ListeningPortFormatting.filter([], query: "300").isEmpty)
    }
}
