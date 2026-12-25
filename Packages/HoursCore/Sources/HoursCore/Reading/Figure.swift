/// A figure that the app shows, by the calendars without which it could be wrong.
///
/// Whatever asks whether a figure is certain asks here, so no page and no widget can judge a
/// missing calendar in its own way.
public enum Figure: CaseIterable, Sendable {
    /// The actual hours, and what the calendars say about the hours of a single day.
    case actualHours
    /// The target hours and all that is measured by them, and which days are off.
    case targetHours
    /// The time with the commute, and whether a day has a commute at all.
    case timeWithCommute
    /// The attendance rate, the remaining on-site days, and whether a day is at home or off.
    case attendance

    /// The roles of which no calendar may be missing.
    var roles: Set<CalendarRole> {
        switch self {
        case .actualHours: [.work]
        case .targetHours: [.work, .vacation, .holidays]
        case .timeWithCommute: [.work, .commute]
        case .attendance: Set(CalendarRole.allCases)
        }
    }
}
