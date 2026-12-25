#if os(macOS)
    import AppKit
    import HoursScreen
    import SwiftUI

    /// The button in the bar of the window that shows the rules by which the app counts.
    struct RulesItem: View {
        /// How wide the rules are, in points: with days on site and without them.
        private static let width = 342.0
        private static let plainWidth = 310.0

        /// What the button says and does, and the rules while they are on show.
        let figures: HomeFigures
        /// Does what a click asks for.
        let take: (Tap) -> Void
        /// Hides the rules, unless something else has hidden them already.
        let close: () -> Void
        @State
        private var closing = ClosingClick()

        private var isShown: Binding<Bool> {
            Binding {
                figures.shownRules != nil
            } set: { isShown in
                // Only the button shows them.
                guard !isShown else { return }
                closing.note(NSApplication.shared.currentEvent?.click)
                close()
            }
        }

        var body: some View {
            Button(action: press) { Image(systemName: "info") }
                .help(Text(verbatim: figures.rules.text))
                .accessibilityLabel(Text(verbatim: figures.rules.spoken))
                .accessibilityIdentifier("rules")
                .popover(isPresented: isShown, arrowEdge: .bottom) {
                    if let page = figures.shownRules {
                        RulesText(page: page)
                            .frame(width: tellsOfSite(page) ? Self.width : Self.plainWidth)
                            .modifier(Look())
                            .accessibilityIdentifier("how it counts")
                    }
                }
        }

        private func tellsOfSite(_ page: RulesPage) -> Bool {
            page.lines.contains { $0.sign == .onSite }
        }

        private func press() {
            let click = NSApplication.shared.currentEvent?.click
            if closing.allows(click), let tap = figures.rules.tap { take(tap) }
        }
    }
#endif
