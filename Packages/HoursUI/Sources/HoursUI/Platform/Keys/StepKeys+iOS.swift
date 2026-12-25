#if os(iOS)
    import HoursScreen
    import SwiftUI

    /// The keys that move the weeks wherever the focus is.
    ///
    /// They belong to buttons that nobody sees. The menu has the ones with the Command key.
    struct StepKeys: ViewModifier {
        private static let steps: [(key: KeyEquivalent, step: Step)] = [
            (.leftArrow, .move(-1)), (.rightArrow, .move(1)), (.home, .today), (.escape, .back),
        ]
        /// The keys that need the strip.
        private static let keys: [KeyEquivalent] = [.pageUp, .pageDown, .upArrow, .downArrow]

        /// The session that takes the steps.
        let session: Session

        /// Whether the strip is there and nothing lies before it that a key could be meant for.
        private var isAtStrip: Bool {
            let (room, place) = (session.screen.room, session.screen.place)
            if case .settings = place.open { return false }
            return room.fits && place.shownDay == nil && !place.showsRules
        }

        private var buttons: some View {
            ZStack {
                ForEach(Self.steps, id: \.step) { shortcut in
                    button(shortcut.key) { session.take(shortcut.step) }
                }
                if isAtStrip {
                    ForEach(Self.keys, id: \.self) { key in
                        button(key) {
                            if let way = ContentKey(key) { session.press(way) }
                        }
                    }
                }
            }
            .buttonStyle(.plain)
            .opacity(0)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }

        func body(content: Content) -> some View {
            content.background { buttons }
        }

        private func button(_ key: KeyEquivalent, act: @escaping () -> Void) -> some View {
            Button("", action: act)
                .keyboardShortcut(key, modifiers: [])
                .focusable(false)
        }
    }
#endif
