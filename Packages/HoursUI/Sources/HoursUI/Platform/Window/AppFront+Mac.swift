#if os(macOS)
    import AppKit
    import SwiftUI

    /// Tells each time that the person comes to the app or leaves it.
    ///
    /// The phase of a scene does not say it here: it stays the same while another app is in front.
    /// The app counts and not its window, so nobody leaves it for the settings.
    struct AppFront: ViewModifier {
        /// Whether the system stops the app soon after the person has left it.
        static let stopsBehind = false

        /// Takes whether the person uses the app now.
        let comes: (Bool) -> Void

        func body(content: Content) -> some View {
            content
                .onAppear { comes(NSApplication.shared.isActive) }
                .onReceive(signals(of: NSApplication.didBecomeActiveNotification)) { _ in
                    comes(true)
                }
                .onReceive(signals(of: NSApplication.didResignActiveNotification)) { _ in
                    comes(false)
                }
        }

        private func signals(of name: Notification.Name) -> NotificationCenter.Publisher {
            NotificationCenter.default.publisher(for: name)
        }
    }
#endif
