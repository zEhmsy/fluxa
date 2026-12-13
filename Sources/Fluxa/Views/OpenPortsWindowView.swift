import FluxaCore
import SwiftUI

// MARK: - KindFilter

/// Coarse category filter for the Open Ports list.
enum KindFilter: CaseIterable, Identifiable {
    case all
    case web
    case database
    case development
    case system

    var id: Self { self }

    var title: String {
        switch self {
        case .all:         return "All"
        case .web:         return "Web"
        case .database:    return "DB"
        case .development: return "Dev"
        case .system:      return "System"
        }
    }

    func match(_ kind: ListeningPort.Kind) -> Bool {
        switch self {
        case .all:         return true
        case .web:         return kind == .webServer
        case .database:    return kind == .database
        case .development: return kind == .development
        case .system:      return kind == .system
        }
    }
}

// MARK: - OpenPortsWindowView

/// Dedicated window listing the TCP ports the current user is listening on, with a guarded Stop.
struct OpenPortsWindowView: View {

    @Environment(PopoverViewModel.self) private var viewModel

    @State private var query: String = ""
    @State private var kindFilter: KindFilter?
    @State private var pendingStop: ListeningPort?

    private var portScanner: PortScannerService { viewModel.portScanner }

    private var visible: [ListeningPort] {
        let searched = ListeningPortFormatting.filter(portScanner.ports, query: query)
        guard let kindFilter else { return searched }
        return searched.filter { kindFilter.match($0.kind) }
    }

    private var emptyMessage: String? {
        if portScanner.ports.isEmpty {
            return portScanner.hasScanned ? "No listening ports" : nil
        }
        return visible.isEmpty ? "No matches" : nil
    }

    var body: some View {
        VStack(spacing: 12) {
            FluxaToolHeader(
                title: "Open Ports",
                subtitle: "\(portScanner.ports.count) listening",
                systemImage: "network",
                tint: FluxaTheme.blue
            )

            searchBar

            if let error = portScanner.errorMessage {
                Text(error)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(FluxaTheme.red)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            FluxaToolCard {
                if let emptyMessage {
                    emptyState(emptyMessage)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    SleekScrollView {
                        LazyVStack(spacing: 0) {
                            ForEach(Array(visible.enumerated()), id: \.element.id) { index, port in
                                portRow(port)
                                if index < visible.count - 1 {
                                    Divider().opacity(0.4)
                                }
                            }
                        }
                    }
                }
            }
        }
        .padding(16)
        .frame(width: 620, height: 520)
        .fluxaPanelSurface()
        .confirmationDialog(
            "Stop \(pendingStop?.processName ?? "") (PID \(pendingStop?.pid ?? 0)) on port \(pendingStop?.port ?? 0)?",
            isPresented: stopBinding,
            titleVisibility: .visible,
            presenting: pendingStop
        ) { port in
            Button("Stop", role: .destructive) {
                Task { await viewModel.portScanner.stop(port) }
            }
            Button("Cancel", role: .cancel) {}
        }
        .onAppear { viewModel.portScanner.setWindowVisible(true) }
        .onDisappear { viewModel.portScanner.setWindowVisible(false) }
    }

    // MARK: - Search

    private var searchBar: some View {
        VStack(spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.secondary)
                TextField("Search port or name", text: $query)
                    .textFieldStyle(.plain)
                    .font(.system(size: 12))
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(RoundedRectangle(cornerRadius: 8, style: .continuous).fill(FluxaTheme.surface))
            .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(FluxaTheme.border, lineWidth: 1))

            HStack(spacing: 6) {
                ForEach(KindFilter.allCases) { filter in
                    let selected = (kindFilter ?? .all) == filter
                    Button {
                        kindFilter = filter == .all ? nil : filter
                    } label: {
                        Text(filter.title)
                            .font(.system(size: 11, weight: .semibold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(selected ? FluxaTheme.blue.opacity(0.18) : Color.clear))
                            .overlay(Capsule().stroke(selected ? FluxaTheme.blue.opacity(0.5) : FluxaTheme.border, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
                Spacer()
            }
        }
    }

    // MARK: - Rows

    private func emptyState(_ message: String) -> some View {
        Text(message)
            .font(.system(size: 12, weight: .medium))
            .foregroundStyle(.secondary)
    }

    private func portRow(_ port: ListeningPort) -> some View {
        HStack(spacing: 12) {
            Text(String(port.port))
                .font(.system(size: 20, weight: .semibold, design: .monospaced))
                .frame(width: 84, alignment: .leading)

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Image(systemName: icon(for: port.kind))
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.secondary)
                    Text(port.processName)
                        .font(.system(size: 13, weight: .semibold))
                    Text("PID \(port.pid)")
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                }
                Text(port.command)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .truncationMode(.middle)
                if let cwd = port.workingDirectory {
                    Text(shortPath(cwd))
                        .font(.system(size: 11))
                        .foregroundStyle(.tertiary)
                        .lineLimit(1)
                        .help(cwd)
                }
            }

            Spacer(minLength: 8)

            exposureBadge(port.exposure)

            Button("Stop", role: .destructive) { pendingStop = port }
                .controlSize(.small)
        }
        .padding(.vertical, 8)
    }

    @ViewBuilder
    private func exposureBadge(_ exposure: ListeningPort.Exposure) -> some View {
        switch exposure {
        case .loopback:      FluxaStatusBadge(text: "localhost", color: .secondary)
        case .allInterfaces: FluxaStatusBadge(text: "all interfaces", color: FluxaTheme.orange)
        case .specific:      FluxaStatusBadge(text: "specific address", color: .secondary)
        }
    }

    private func icon(for kind: ListeningPort.Kind) -> String {
        switch kind {
        case .webServer:   return "globe"
        case .database:    return "cylinder"
        case .development: return "hammer"
        case .system:      return "gearshape"
        case .other:       return "app"
        }
    }

    /// Last two path components, e.g. `/Users/me/dev/app` → `dev/app`.
    private func shortPath(_ path: String) -> String {
        path.split(separator: "/").suffix(2).joined(separator: "/")
    }

    private var stopBinding: Binding<Bool> {
        Binding(
            get: { pendingStop != nil },
            set: { if !$0 { pendingStop = nil } }
        )
    }
}
