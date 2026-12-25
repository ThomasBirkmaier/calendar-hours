#if os(macOS)
    import AppKit
    import HoursScreen
    import SwiftUI

    /// Keeps the focus in the content when the view that has it goes away.
    ///
    /// The focus goes to the view that is now what the last one was, or to the strip when there is
    /// none. From days on site that are gone, it goes to the hours of the same period.
    ///
    /// Without a focus, no key would reach the content any more. So each view that takes it is a
    /// `ContentStop`.
    struct FocusKeeper: ViewModifier {
        /// What has to change before the focus is looked at anew.
        private struct Watch: Equatable {
            let isLost: Bool
            let isCovered: Bool
        }

        /// Long enough for the next view to be there, in seconds.
        private static let pause = 0.02

        /// What has the focus.
        let stop: FocusState<ContentStop?>.Binding
        /// The session that is seen.
        let session: Session
        @State
        private var last = ContentStop.strip

        /// Whether the rules lie above the content and take the keys.
        private var isCovered: Bool { session.screen.place.showsRules }
        /// Whether the focus is in the bar of the window.
        private var isInBar: Bool {
            guard let window = NSApplication.shared.keyWindow, let content = window.contentView,
                let view = window.firstResponder as? NSView
            else { return false }
            return !view.isDescendant(of: content)
        }

        func body(content: Content) -> some View {
            content
                .onChange(of: stop.wrappedValue) { last = $1 ?? last }
                .onChange(of: session.jumps) {
                    // Without motion, new views take the place of the old ones at each step. One
                    // that is gone still counts as the one with the focus, but answers no key.
                    if stop.wrappedValue != .strip { stop.wrappedValue = nil }
                }
                .task(
                    id: Watch(isLost: stop.wrappedValue == nil, isCovered: isCovered),
                    giveBack,
                )
        }

        private func giveBack() async {
            for next in [last, last.hours, .strip].compactMap(\.self) {
                try? await Task.sleep(for: .seconds(Self.pause))
                guard !Task.isCancelled, stop.wrappedValue == nil, !isCovered, !isInBar
                else { return }
                stop.wrappedValue = next
            }
        }
    }
#endif
