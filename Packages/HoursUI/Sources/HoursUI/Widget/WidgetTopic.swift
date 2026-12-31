/// What a widget of the app tells of.
enum WidgetTopic: Sendable {
    /// The hours of this week.
    case hours
    /// This month, and in the round widget the year as well.
    case month
    /// This week, this month and this year, each with one figure.
    case periods
    /// This week and the six weeks before it, calmly.
    case weeks
}
