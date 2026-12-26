#if os(macOS)
    import HoursScreen
    import SwiftUI

    /// The menu of the calendars that hold neither work nor days off, with a tick at the one on the
    /// strip.
    struct OtherCalendarsMenu: View {
        /// The calendars, also while something else has their place in the window.
        let calendars: [OtherCalendarFigure]
        /// Does what an item asks for.
        let take: (Step) -> Void

        var body: some View {
            Menu(MenuWords.others) {
                ForEach(calendars) { calendar in
                    Toggle(calendar.name, isOn: isOpen(calendar))
                }
            }
            .disabled(calendars.isEmpty)
        }

        private func isOpen(_ calendar: OtherCalendarFigure) -> Binding<Bool> {
            Binding {
                calendar.isOpen
            } set: { _ in
                take(calendar.step)
            }
        }
    }
#endif
