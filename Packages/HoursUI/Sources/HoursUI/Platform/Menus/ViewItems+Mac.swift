#if os(macOS)
    import HoursCore
    import HoursScreen
    import SwiftUI

    /// What stands in the menu “View”: what the strip frames, what is open, and the ways through
    /// time.
    struct ViewItems: View {
        /// The lengths that the strip can frame, each with its key.
        private static let units: [(unit: Period.Unit, key: KeyEquivalent)] = [
            (.week, "1"), (.month, "2"), (.year, "3"),
        ]

        /// Where the person is, or nil before the window is there.
        let place: Place?
        /// What the strip goes on by.
        let strip: StripValue
        /// The figures on show, or nil while there are none.
        let figures: HomeFigures?
        /// Does what an item asks for, or nothing when all is as asked.
        let take: (Step?) -> Void

        private var unit: Period.Unit { place?.unit ?? .week }

        var body: some View {
            Group {
                ForEach(Self.units, id: \.unit) { item in
                    Toggle(MenuWords.name(of: item.unit), isOn: frames(item.unit))
                        .keyboardShortcut(item.key)
                }
                Divider()
                if place?.countsDaysOnSite == true {
                    Toggle(MenuWords.daysOnSite, isOn: showsDaysOnSite)
                        .keyboardShortcut("4")
                        .disabled(figures?.hasDaysOnSite != true)
                }
                OtherCalendarsMenu(calendars: figures?.others?.all ?? [], take: take)
                Divider()
                Button(WayToToday.name) { take(.today) }
                    .keyboardShortcut("t")
                    .disabled(figures?.today == nil)
                Button(strip.previousName) { take(.move(-1)) }
                    .keyboardShortcut(.leftArrow)
                Button(strip.nextName) { take(.move(1)) }
                    .keyboardShortcut(.rightArrow)
            }
            .disabled(figures == nil)
        }

        private var showsDaysOnSite: Binding<Bool> {
            Binding {
                place?.showsDaysOnSite == true
            } set: { _ in
                take(place?.stepToDaysOnSite)
            }
        }

        /// Returns whether the strip frames periods of a length, and what lets it do so.
        private func frames(_ next: Period.Unit) -> Binding<Bool> {
            Binding {
                next == unit
            } set: { _ in
                take(place?.step(toFrame: next))
            }
        }
    }
#endif
