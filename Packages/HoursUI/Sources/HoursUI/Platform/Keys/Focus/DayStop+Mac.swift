#if os(macOS)
    import HoursScreen
    import SwiftUI

    /// The stop of the Tab key on the days of an opened week, with the ring on one of them.
    ///
    /// It is none of the buttons of the days. These go while the strip runs to another week, and
    /// the focus would go with them.
    struct DayStop: View {
        private static let arrows: Set<KeyEquivalent> = [.upArrow, .downArrow]

        /// The session whose week is open.
        let session: Session
        @State
        private var choice = DayChoice()
        @Environment(\.contentStop)
        private var stop
        @Environment(\.textScale)
        private var text
        @Environment(\.displayScale)
        private var density

        var body: some View {
            let rows = session.seenDays(text: text, density: density)
            Board {
                if let row = choice.row(in: rows, today: session.screen.today) {
                    ring
                        .onKeyPress(keys: Self.arrows, phases: [.down, .repeat]) { press in
                            guard press.modifiers.isDisjoint(with: ContentKey.others) else {
                                return .ignored
                            }
                            choice.go(press.key == .upArrow ? -1 : 1, from: row, in: rows)
                            return .handled
                        }
                        .onKeyPress(keys: [.space, .return], phases: .down) { press in
                            guard press.modifiers.isDisjoint(with: ContentKey.others) else {
                                return .ignored
                            }
                            session.take(.day(row.id))
                            return .handled
                        }
                        .fills(CGRect(row.box))
                }
            }
            .onChange(of: session.screen.place.shownDay, initial: true) { choice.follow($1) }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }

        private var ring: some View {
            Color.clear
                .contentShape(.focusEffect, .rect(cornerRadius: PressFill.corner))
                .focusable(interactions: .edit)
                .focused(stop, equals: .days)
                .onDisappear { if stop.wrappedValue == .days { ContentFocus.giveBack(stop) } }
        }
    }
#endif
