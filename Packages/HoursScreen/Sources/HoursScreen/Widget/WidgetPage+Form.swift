import HoursCore

extension WidgetPage {
    /// The forms of the widgets, as far as they show something different.
    public enum Form: CaseIterable, Sendable {
        /// The small widget on the Home Screen and on the desktop.
        case small
        /// The medium widget on the Home Screen and on the desktop.
        case medium
        /// The large widget on the Home Screen, with a list of the weeks before the one that is
        /// read.
        case large
        /// The calm large widget on the Home Screen, with the present week and the six before it as
        /// columns.
        case sevenWeeks
        /// The rectangle on the Lock Screen, with the attendance rate of the week.
        case rectangle
        /// The other widgets of the week on the Lock Screen: the round one and the line above the
        /// time.
        case lockScreen
        /// The small widget of the current month.
        case month
        /// The round widget of the current month and year on the Lock Screen.
        case roundMonth
        /// The round widget that has the current week as well.
        case roundWeek

        /// How many weeks the widget shows before the one that is read, or before the present one
        /// where they keep their places.
        public var listedWeeks: Int {
            switch self {
            case .large: Design.LargeWidget.rows
            case .sevenWeeks: Design.SevenWeeks.earlierWeeks
            case .small, .medium, .rectangle, .lockScreen, .month, .roundMonth, .roundWeek: 0
            }
        }

        /// Returns the week that the widget reads on a day, or nil for a widget without a choice.
        ///
        /// In the widget of seven weeks no other week than these can be read, because the glass
        /// would have no place.
        func week(readOn day: Day, choosing chosen: Period?) -> Period? {
            let present = Period(.week, containing: day)
            switch self {
            case .large: return chosen ?? present
            case .sevenWeeks:
                let first = present.advanced(by: -listedWeeks).days.lowerBound
                return chosen.flatMap { $0.days.lowerBound >= first ? $0 : nil } ?? present
            case .small, .medium, .rectangle, .lockScreen, .month, .roundMonth, .roundWeek:
                return nil
            }
        }

        /// Whether old figures say when they were read.
        ///
        /// Below a single figure a cause has the place of the age.
        func showsAge(beside note: Note?) -> Bool {
            switch self {
            case .small, .month: note == nil
            case .medium, .large, .sevenWeeks: true
            case .rectangle, .lockScreen, .roundMonth, .roundWeek: false
            }
        }
    }
}
