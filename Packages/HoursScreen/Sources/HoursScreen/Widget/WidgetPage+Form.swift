import HoursCore

extension WidgetPage {
    /// The forms of the widgets, as far as they show something different.
    public enum Form: CaseIterable, Sendable {
        /// The small widget on the Home Screen and on the desktop.
        case small
        /// The medium widget on the Home Screen and on the desktop.
        case medium
        /// All widgets on the Lock Screen: the circle, the rectangle and the line above the time.
        case lockScreen

        /// Whether a row has the attendance rate.
        var showsRate: Bool { self == .medium }
        /// Whether old figures say when they were read.
        ///
        /// Below a single figure a cause has the place of the age.
        func showsAge(beside note: Note?) -> Bool {
            switch self {
            case .small: note == nil
            case .medium: true
            case .lockScreen: false
            }
        }

        /// Returns the periods around a day that have a row.
        func periods(around day: Day) -> [Period] {
            let units = self == .medium ? Period.Unit.allCases : [.week]
            return units.map { Period($0, containing: day) }
        }
    }
}
