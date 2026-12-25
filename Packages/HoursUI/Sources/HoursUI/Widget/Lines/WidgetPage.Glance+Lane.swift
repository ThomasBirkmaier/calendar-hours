import HoursScreen

extension WidgetPage.Glance {
    /// The line as one bar, which is all that a round widget has room for.
    var lane: Lane? {
        switch line {
        case .week(let week): Lane(week)
        case .hours(let hours): Lane(hours, today: nil)
        case .onSite(let onSite): Lane(onSite)
        case nil: nil
        }
    }
}
