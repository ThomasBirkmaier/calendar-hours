#if os(macOS)
    import HoursCore
    import HoursScreen
    import SwiftUI

    /// The stop of the Tab key on the days of the week, with the ring on one of them.
    ///
    /// It is none of the buttons of the days. These go while the strip runs to another week, and
    /// the focus would go with them.
    struct DayStop: View {
        private static let arrows: Set<KeyEquivalent> = [.upArrow, .downArrow]

        /// The session whose days are seen.
        let session: Session
        @State
        private var choice = DayChoice()
        @Environment(\.contentStop)
        private var stop
        @Environment(\.displayScale)
        private var density

        var body: some View {
            let rows = session.seenDays(density: density)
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
                            session.press(on: row.id)
                            return .handled
                        }
                        .fills(CGRect(row.box))
                }
            }
            .onChange(of: readDay, initial: true) { choice.follow($1) }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }

        /// The day whose events are open or of which one is read, or nil without any.
        private var readDay: Day? {
            let place = session.screen.place
            return place.shownDay ?? place.event?.day
        }

        private var ring: some View {
            Color.clear
                .focusable(interactions: .edit)
                .stands(for: .days, in: stop)
                .modifier(FocusRing(stop: .days, form: PressFill.form))
        }
    }
#endif
