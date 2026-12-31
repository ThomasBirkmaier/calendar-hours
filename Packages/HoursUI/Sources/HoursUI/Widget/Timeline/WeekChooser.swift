import HoursScreen

/// A widget in which somebody can choose a week with a tap.
///
/// Each one reads its own choice, because the system asks only the widget that was tapped for a new
/// page. Its name is the one under which the choice is kept.
enum WeekChooser: String {
    /// The large widget with the list of the weeks.
    case list = "widget-week"
    /// The widget of seven weeks.
    case columns = "widget-weeks"

    /// Creates the one of this form, or nil for a widget that always shows the present week.
    init?(_ form: WidgetPage.Form) {
        switch form {
        case .large: self = .list
        case .sevenWeeks: self = .columns
        case .small, .medium, .rectangle, .lockScreen, .month, .roundMonth, .roundWeek: return nil
        }
    }
}
