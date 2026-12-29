import CoreGraphics
import Foundation

/// Owns the event tap that sees scroll events before apps do.
@MainActor
final class ScrollTap {
    /// Called when macOS disables the tap, for example after a slow response.
    var onDisabled: (() -> Void)?

    private var port: CFMachPort?
    private var source: CFRunLoopSource?

    /// Creates the tap if needed and makes sure it is enabled.
    func start() {
        if let port, CFMachPortIsValid(port) {
            if !CGEvent.tapIsEnabled(tap: port) {
                CGEvent.tapEnable(tap: port, enable: true)
            }
            return
        }
        stop()

        guard
            let port = CGEvent.tapCreate(
                tap: .cgSessionEventTap,
                place: .tailAppendEventTap,
                options: .defaultTap,
                eventsOfInterest: CGEventMask(1) << CGEventType.scrollWheel.rawValue,
                callback: handleTapEvent,
                userInfo: Unmanaged.passUnretained(self).toOpaque()),
            let source = CFMachPortCreateRunLoopSource(nil, port, 0)
        else { return }

        // Common modes keep the tap responsive while the menu is open.
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        self.port = port
        self.source = source
    }

    func stop() {
        if let source {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), source, .commonModes)
        }
        if let port {
            CGEvent.tapEnable(tap: port, enable: false)
            CFMachPortInvalidate(port)
        }
        source = nil
        port = nil
    }
}

private func handleTapEvent(
    proxy: CGEventTapProxy, type: CGEventType, event: CGEvent, userInfo: UnsafeMutableRawPointer?
) -> Unmanaged<CGEvent>? {
    switch type {
    case .scrollWheel:
        reverseWheelScroll(event)
    case .tapDisabledByTimeout, .tapDisabledByUserInput:
        if let userInfo {
            let tap = Unmanaged<ScrollTap>.fromOpaque(userInfo).takeUnretainedValue()
            // Deferred so the tap is never torn down inside its own callback.
            DispatchQueue.main.async { tap.onDisabled?() }
        }
    default:
        break
    }
    return Unmanaged.passUnretained(event)
}
