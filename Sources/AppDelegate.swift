import AppKit
import ApplicationServices
import ServiceManagement

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private static let reversalKey = "reverseMouseWheel"

    private let tap = ScrollTap()
    private var statusItem: NSStatusItem?
    private var accessTimer: Timer?

    private let grantItem = NSMenuItem(
        title: "Grant access...", action: #selector(grantAccess), keyEquivalent: "")
    private let grantSeparator = NSMenuItem.separator()
    private let reverseItem = NSMenuItem(
        title: "Reverse mouse wheel", action: #selector(toggleReversal), keyEquivalent: "")
    private let loginItem = NSMenuItem(
        title: "Start at login", action: #selector(toggleLoginItem), keyEquivalent: "")

    func applicationDidFinishLaunching(_ notification: Notification) {
        UserDefaults.standard.register(defaults: [Self.reversalKey: true])
        setUpMenu()

        tap.onDisabled = { [weak self] in self?.refresh() }
        refresh()

        // macOS has no documented notification for Accessibility changes.
        let timer = Timer(
            timeInterval: 2, target: self, selector: #selector(refresh), userInfo: nil,
            repeats: true)
        RunLoop.main.add(timer, forMode: .common)
        accessTimer = timer
    }

    func applicationWillTerminate(_ notification: Notification) {
        tap.stop()
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        refresh()
        loginItem.state = SMAppService.mainApp.status == .enabled ? .on : .off
    }

    private func setUpMenu() {
        let menu = NSMenu()
        menu.delegate = self
        for item in [grantItem, reverseItem, loginItem] { item.target = self }
        menu.items = [
            grantItem,
            grantSeparator,
            reverseItem,
            loginItem,
            .separator(),
            NSMenuItem(
                title: "Quit", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"),
        ]

        let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem.button?.image = NSImage(
            systemSymbolName: "computermouse", accessibilityDescription: "Wheel Reverser")
        statusItem.menu = menu
        self.statusItem = statusItem
    }

    /// Matches the tap and the menu to the saved choice and current access.
    @objc private func refresh() {
        let reversalOn = UserDefaults.standard.bool(forKey: Self.reversalKey)
        let hasAccess = AXIsProcessTrusted()

        if reversalOn && hasAccess {
            tap.start()
        } else {
            tap.stop()
        }

        reverseItem.state = reversalOn ? .on : .off
        grantItem.isHidden = hasAccess
        grantSeparator.isHidden = hasAccess
    }

    @objc private func toggleReversal() {
        let defaults = UserDefaults.standard
        defaults.set(!defaults.bool(forKey: Self.reversalKey), forKey: Self.reversalKey)
        refresh()
    }

    @objc private func grantAccess() {
        // Asking with a prompt adds the app to the Accessibility list.
        _ = AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary)
        let settings =
            "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
        if let url = URL(string: settings) {
            NSWorkspace.shared.open(url)
        }
    }

    @objc private func toggleLoginItem() {
        let service = SMAppService.mainApp
        do {
            if service.status == .enabled {
                try service.unregister()
            } else {
                try service.register()
            }
        } catch {
            if service.status != .requiresApproval {
                showAlert(
                    title: "Could not change Start at login", text: error.localizedDescription)
                return
            }
        }
        if service.status == .requiresApproval {
            showAlert(
                title: "Start at login needs your approval",
                text: "Turn on Wheel Reverser under Login Items in System Settings.")
            SMAppService.openSystemSettingsLoginItems()
        }
    }

    private func showAlert(title: String, text: String) {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = text
        NSApp.activate(ignoringOtherApps: true)
        alert.runModal()
    }
}
