import Foundation
import AppKit
import FluxaCore
import Observation

// MARK: - PopoverViewModel

/// Central coordinator for all Fluxa quick actions.
/// Owns service instances, manages toggle state, and surfaces errors to the UI.
@Observable
@MainActor
final class PopoverViewModel {

    // MARK: - Services

    private let keepAwake = KeepAwakeService()
    private let darkMode = DarkModeService()
    private let desktopIcons = DesktopIconService()
    private let hiddenFiles = FinderHiddenFilesService()
    private let dockAutohide = DockAutohideService()
    private let screenSaver = ScreenSaverService()
    let screenClean = ScreenCleanService()
    private let urlCleanerService = URLCleanerService()
    private let colorPickerService = ColorPickerService()
    let keyboardShield = KeyboardShieldService()
    private let focusMode = FocusModeService()
    let audioOutput = AudioOutputService()
    let bluetoothAudio = BluetoothAudioService()
    let processKiller = ProcessKillerService()
    let peripheralBattery = PeripheralBatteryService()
    private let micMute = MicrophoneMuteService()
    let launchAtLogin = LaunchAtLoginService()
    let lidAngleMonitor = LidAngleMonitor()
    let portScanner = PortScannerService()
    let trackpadWeight = TrackpadWeightService()
    let agentUsage = AgentUsageService()
    let systemStats = SystemStatsService()
    let alertEvaluator = AlertEvaluator(notifier: SystemAlertNotifier())
    let githubProfile = GitHubProfileService()
    let permissions = PermissionsService()
    let updates = UpdateService()
    let screenDraw: ScreenDrawService

    // MARK: - Observable State

    /// Boolean state for each toggle-style action, keyed by ActionID raw value.
    var toggleStates: [String: Bool] = [:]

    /// Non-nil when an error message should be shown in the UI.
    var errorMessage: String?

    /// Controls presentation of the Focus Mode onboarding sheet.
    var isShowingFocusOnboarding = false

    /// Signals PopoverRootView to open the Lid Angle monitor window.
    var isShowingLidAngle = false

    /// Signals PopoverRootView to open the Open Ports window.
    var isShowingOpenPorts = false

    /// Signals PopoverRootView to open the Trackpad Scale window.
    var isShowingTrackpadScale = false

    /// Signals PopoverRootView to open the Screen Draw tools panel.
    var isShowingScreenDraw = false

    /// Signals PopoverRootView to open the Agent Usage charts window.
    var isShowingAgentUsage = false

    /// Signals PopoverRootView to open the live system history dashboard.
    var isShowingSystemStats = false

    var isShowingPermissionsSetup = false

    /// True while the menu bar strip is collapsed to the logo because the notch hides it.
    /// Written by `MenuBarStripLabel`; only the popover reads it.
    var menuBarCollapsedByNotch = false

    /// Whether an async action is in progress (disables controls during transitions).
    var isBusy = false

    /// Identifies the action responsible for `isBusy`, allowing the Control Deck to show loading
    /// feedback on the correct module without moving service logic into the view.
    private(set) var busyActionID: ActionID?

    /// Weak reference to the MenuBarExtra window, set by PopoverRootView on first appear.
    /// Used by the global hotkey to toggle the popover.
    weak var menuBarWindow: NSWindow?

    // MARK: - Computed

    /// The name of the currently active audio output device for display in the row subtitle.
    var currentOutputDeviceName: String {
        audioOutput.currentDevice?.name ?? "No device"
    }

    /// Returns a dynamic subtitle override for actions whose subtitle changes at runtime.
    /// Returns nil for actions with static subtitles (use the catalog subtitle instead).
    func dynamicSubtitle(for id: ActionID) -> String? {
        switch id {
        case .keepAwake:
            guard keepAwake.isActive, let expiry = keepAwake.expiresAt else { return nil }
            return "On until \(expiry.formatted(date: .omitted, time: .shortened))"
        case .audioOutput:
            return currentOutputDeviceName
        case .bluetoothAudio:
            guard bluetoothAudio.hasPermission else { return "Set up Bluetooth permission" }
            let connected = bluetoothAudio.devices.filter(\.isConnected)
            if connected.isEmpty { return "Not connected" }
            return connected.map(\.name).joined(separator: ", ")
        case .micMute:
            return micMute.isAvailable ? micMute.currentInputDeviceName : "Volume control not available"
        case .screenDraw:
            return screenDraw.isActive
                ? "Active (\(screenDraw.activeMode.displayName) — \(screenDraw.activeTool.displayName))"
                : nil
        default:
            return nil
        }
    }

    // MARK: - Settings

    private let settings: AppSettings

    // MARK: - Init

    init(settings: AppSettings) {
        self.settings = settings
        self.screenDraw = ScreenDrawService(settings: settings)
        refreshStates()
        audioOutput.refresh()
        audioOutput.startMonitoring()
        // micMute starts monitoring in its own init

        // Keep the menu bar strip current without the popover ever being opened. Gated on the
        // user's selection, so an install with no pinned agent makes no request.
        agentUsage.startAutoRefresh(
            isEnabled: { [settings] in !settings.usageMetricIDs.isEmpty },
            interval: { [settings] in settings.usageRefreshInterval }
        )

        // Same stance for the system readings: the loop exists from launch, but samples nothing
        // until at least one metric is on show somewhere or one threshold needs evaluation.
        let alertEvaluator = self.alertEvaluator
        systemStats.onSample = { [weak alertEvaluator, settings] sample in
            alertEvaluator?.evaluate(
                sample: sample,
                thresholds: settings.alertThresholds,
                intervalSeconds: settings.systemStatsInterval.seconds
            )
        }
        systemStats.start(
            isEnabled: { [settings] in
                !settings.systemMetricIDs.isEmpty || !settings.systemMenuBarMetricIDs.isEmpty
                    || settings.alertThresholds.contains(where: \.isEnabled)
            },
            interval: { [settings] in settings.systemStatsInterval }
        )

        peripheralBattery.start()

        // Keep the toggle in sync when a timed Keep Awake expires on its own.
        keepAwake.onAutoDeactivate = { [weak self] in
            guard let self else { return }
            self.toggleStates[ActionID.keepAwake.rawValue] = self.keepAwake.isActive
        }
    }

    // MARK: - Toggle Actions

    /// Handles toggle events for stateful on/off actions.
    func toggleAction(_ id: ActionID) async {
        clearError()
        isBusy = true
        busyActionID = id
        defer {
            isBusy = false
            busyActionID = nil
        }

        let current = toggleStates[id.rawValue] ?? false
        let desiredActive = !current

        do {
            switch id {
            case .keepAwake:
                if desiredActive { try keepAwake.activate() } else { keepAwake.deactivate() }
                toggleStates[id.rawValue] = keepAwake.isActive

            case .darkMode:
                try await darkMode.setDark(desiredActive)
                toggleStates[id.rawValue] = desiredActive

            case .desktopIcons:
                if desiredActive { try await desktopIcons.activate() } else { try await desktopIcons.deactivate() }
                toggleStates[id.rawValue] = desktopIcons.isActive

            case .hiddenFiles:
                if desiredActive { try await hiddenFiles.activate() } else { try await hiddenFiles.deactivate() }
                toggleStates[id.rawValue] = hiddenFiles.isActive

            case .dockAutohide:
                if desiredActive { try await dockAutohide.activate() } else { try await dockAutohide.deactivate() }
                toggleStates[id.rawValue] = dockAutohide.isActive

            case .lockKeyboard:
                if desiredActive {
                    do {
                        try keyboardShield.activate()
                    } catch KeyboardShieldService.ActivationError.accessibilityPermissionRequired {
                        permissions.showsWelcome = false
                        isShowingPermissionsSetup = true
                        return
                    }
                } else {
                    keyboardShield.deactivate()
                }
                toggleStates[id.rawValue] = keyboardShield.isActive

            case .micMute:
                guard micMute.isAvailable else {
                    errorMessage = "Volume control is not available for the current input device."
                    return
                }
                try micMute.toggle()
                toggleStates[id.rawValue] = micMute.isMuted

            case .focusMode:
                // Show onboarding if the user hasn't completed setup yet
                guard settings.focusModeOnboardingComplete else {
                    isBusy = false
                    isShowingFocusOnboarding = true
                    return
                }
                do {
                    if desiredActive {
                        try await focusMode.enable()
                    } else {
                        try await focusMode.disable()
                    }
                    // Optimistic state — system state not readable via public API
                    settings.focusModeEnabled = desiredActive
                    toggleStates[id.rawValue] = desiredActive
                } catch {
                    // Shortcut missing or deleted — reset onboarding so user can reinstall
                    toggleStates[id.rawValue] = current
                    settings.focusModeOnboardingComplete = false
                    isBusy = false
                    isShowingFocusOnboarding = true
                    return
                }

            default:
                break
            }
        } catch {
            errorMessage = error.localizedDescription
            toggleStates[id.rawValue] = current // revert on failure
        }
    }

    /// Activates Keep Awake with an automatic shut-off timer (nil = indefinitely).
    /// Called from the timer menu on the Keep Awake row.
    func activateKeepAwake(for duration: TimeInterval?) {
        clearError()
        do {
            try keepAwake.activate(for: duration)
            toggleStates[ActionID.keepAwake.rawValue] = keepAwake.isActive
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Momentary Actions

    /// Triggers one-shot actions such as Screen Saver, Screen Clean, URL Cleaner, and Color Picker.
    func triggerAction(_ id: ActionID, closePopover: (() -> Void)? = nil) async {
        clearError()
        isBusy = true
        busyActionID = id
        defer {
            isBusy = false
            busyActionID = nil
        }

        do {
            switch id {
            case .screenSaver:
                closePopover?()
                try await Task.sleep(for: .milliseconds(200))
                try await screenSaver.perform()

            case .screenClean:
                closePopover?()
                try await Task.sleep(for: .milliseconds(200))
                screenClean.activate()

            case .urlCleaner:
                _ = urlCleanerService.cleanClipboard()

            case .colorPicker:
                closePopover?()
                try await Task.sleep(for: .milliseconds(200))
                _ = await colorPickerService.pickColor()

            case .lidAngle:
                isShowingLidAngle = true

            case .openPorts:
                isShowingOpenPorts = true

            case .trackpadScale:
                isShowingTrackpadScale = true

            case .screenDraw:
                isShowingScreenDraw = true

            default:
                break
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Audio Device Selection

    /// Switches the system audio output to the given device.
    func selectAudioDevice(_ device: AudioDevice) {
        do {
            try audioOutput.select(device)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Connects or disconnects a paired Bluetooth audio device.
    func toggleBluetoothDevice(_ id: String) async {
        clearError()
        isBusy = true
        busyActionID = .bluetoothAudio
        defer {
            isBusy = false
            busyActionID = nil
        }
        do {
            try await bluetoothAudio.toggleConnection(for: id)
        } catch {
            errorMessage = error.localizedDescription
            bluetoothAudio.refresh()
        }
    }

    // MARK: - State Refresh

    /// Re-reads system state for all toggleable actions. Called on popover appear.
    func refreshStates() {
        toggleStates[ActionID.keepAwake.rawValue] = keepAwake.isActive
        toggleStates[ActionID.darkMode.rawValue] = darkMode.isActive
        toggleStates[ActionID.desktopIcons.rawValue] = desktopIcons.isActive
        toggleStates[ActionID.hiddenFiles.rawValue] = hiddenFiles.isActive
        toggleStates[ActionID.dockAutohide.rawValue] = dockAutohide.isActive
        toggleStates[ActionID.lockKeyboard.rawValue] = keyboardShield.isActive
        toggleStates[ActionID.focusMode.rawValue] = settings.focusModeEnabled
        micMute.refresh()
        toggleStates[ActionID.micMute.rawValue] = micMute.isMuted
        audioOutput.refresh()
        bluetoothAudio.refresh()
        processKiller.refresh()
        peripheralBattery.refresh()
        // Fire-and-forget: throttled internally, and a failure only affects the usage strip.
        agentUsage.refresh()
        // So the system strip shows current numbers the moment the popover opens, rather than
        // whatever the last background tick left behind.
        systemStats.refreshNow()
    }

    /// Called from FocusOnboardingView when the user taps "Done".
    func completeFocusOnboarding() {
        settings.focusModeOnboardingComplete = true
        isShowingFocusOnboarding = false
    }

    // MARK: - Global Shortcut

    func checkForUpdates() {
        guard updates.canCheckForUpdates else { return }
        menuBarWindow?.orderOut(nil)
        updates.checkForUpdates()
    }

    /// Toggles the MenuBarExtra window visibility. Called by the global hotkey.
    /// No-op if the window reference has not been captured yet (requires at least one popover open).
    func toggleMenuBarWindow() {
        guard let window = menuBarWindow else { return }
        if window.isVisible {
            window.orderOut(nil)
        } else {
            window.makeKeyAndOrderFront(nil)
        }
    }

    // MARK: - Cleanup (called from AppDelegate.applicationWillTerminate)

    func cleanup() {
        keepAwake.cleanup()
        screenClean.deactivate()
        keyboardShield.deactivate()
        audioOutput.stopMonitoring()
        micMute.cleanup()
        micMute.stopMonitoring()
        trackpadWeight.stop()
        agentUsage.stopAutoRefresh()
        systemStats.stop()
        peripheralBattery.stop()
    }

    // MARK: - Private

    private func clearError() {
        errorMessage = nil
    }
}
