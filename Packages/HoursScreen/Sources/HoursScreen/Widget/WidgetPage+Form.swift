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

        /// How many weeks the widget lists before the one that is read.
        public var listedWeeks: Int { self == .large ? Design.LargeWidget.rows : 0 }

        /// Whether old figures say when they were read.
        ///
        /// Below a single figure a cause has the place of the age.
        func showsAge(beside note: Note?) -> Bool {
            switch self {
            case .small, .month: note == nil
            case .medium, .large: true
            case .rectangle, .lockScreen, .roundMonth, .roundWeek: false
            }
        }
    }
}
