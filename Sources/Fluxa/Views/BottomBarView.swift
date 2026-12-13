import SwiftUI

// MARK: - BottomBarView

/// The bottom section of the Fluxa popover with Customize, About, and Quit buttons.
struct BottomBarView: View {

    let onCustomize: () -> Void
    let onAbout: () -> Void
    var onScreenDraw: (() -> Void)? = nil
    var onOpenPorts: (() -> Void)? = nil

    var body: some View {
        HStack(spacing: 0) {
            // Customize button
            Button(action: onCustomize) {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 12, weight: .semibold))
            }
            .help("Customize")
            .accessibilityLabel("Customize")
            .buttonStyle(BottomBarButtonStyle(tint: FluxaTheme.accent, isEmphasized: true))

            if let onOpenPorts {
                Button(action: onOpenPorts) {
                    Image(systemName: "network")
                        .font(.system(size: 12, weight: .medium))
                }
                .buttonStyle(BottomBarButtonStyle(tint: FluxaTheme.blue, isEmphasized: false))
                .help("Open Ports")
                .accessibilityLabel("Open Ports")
            }

            if let onScreenDraw {
                Button(action: onScreenDraw) {
                    Image(systemName: "pencil.and.outline")
                        .font(.system(size: 12, weight: .medium))
                }
                .buttonStyle(BottomBarButtonStyle(tint: FluxaTheme.indigo, isEmphasized: false))
                .help("Screen Draw")
                .accessibilityLabel("Screen Draw")
            }

            Button(action: onAbout) {
                Image(systemName: "info.circle")
                    .font(.system(size: 12, weight: .medium))
            }
            .buttonStyle(BottomBarButtonStyle(tint: Color.secondary, isEmphasized: false))
            .help("About Fluxa")
            .accessibilityLabel("About Fluxa")

            Spacer()

            // Quit button
            Button {
                NSApplication.shared.terminate(nil)
            } label: {
                Image(systemName: "power")
                    .font(.system(size: 12, weight: .medium))
            }
            .buttonStyle(BottomBarButtonStyle(tint: FluxaTheme.red, isEmphasized: false))
            .help("Quit Fluxa")
            .accessibilityLabel("Quit Fluxa")
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 9)
        .background(FluxaTheme.surface)
        .overlay(alignment: .top) {
            FluxaPanelDivider(horizontalInset: 0)
        }
    }
}

// MARK: - BottomBarButtonStyle

struct BottomBarButtonStyle: ButtonStyle {
    let tint: Color
    let isEmphasized: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(tint)
            .padding(.horizontal, 9)
            .padding(.vertical, 6)
            .background(
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .fill(backgroundColor(isPressed: configuration.isPressed))
            )
            .overlay {
                if isEmphasized {
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .stroke(tint.opacity(0.24), lineWidth: 1)
                }
            }
            .contentShape(Rectangle())
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.08), value: configuration.isPressed)
    }

    private func backgroundColor(isPressed: Bool) -> Color {
        if isEmphasized {
            return tint.opacity(isPressed ? 0.18 : 0.10)
        }
        return isPressed ? FluxaTheme.pressedFill : Color.clear
    }
}
