extension WidgetPage {
    /// The forms of the widgets, as far as they show something different.
    public enum Form: CaseIterable, Sendable {
        /// The small widget on the Home Screen and on the desktop.
        case small
        /// The medium widget on the Home Screen and on the desktop.
        case medium
        /// All widgets of the week on the Lock Screen: the circle, the rectangle and the line above
        /// the time.
        case lockScreen
        /// The small widget of the current month.
        case month
        /// The round widget of the current month on the Lock Screen.
        case roundMonth

        /// Whether old figures say when they were read.
        ///
        /// Below a single figure a cause has the place of the age.
        func showsAge(beside note: Note?) -> Bool {
            switch self {
            case .small, .month: note == nil
            case .medium: true
            case .lockScreen, .roundMonth: false
            }
        }
    }
}
