import HoursCore

extension TitleList {
    /// The role of the calendars whose events have the titles.
    var role: CalendarRole {
        switch self {
        case .commute, .sickness: .work
        case .holidays: .holidays
        }
    }
}
