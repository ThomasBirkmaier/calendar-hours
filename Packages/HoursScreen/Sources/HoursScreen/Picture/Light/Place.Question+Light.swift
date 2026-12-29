import HoursCore

extension Place.Question {
    /// What the sentence with this question is about, or nothing when it is not seen beside the
    /// settings, such as the other calendars.
    var subjects: Set<Light.Part> {
        switch self {
        case .calendars(.work): [.hours, .names, .site, .home, .scale]
        case .calendars(.vacation), .calendars(.holidays), .titles: [.daysOff, .scale]
        case .calendars(.commute): [.commute, .site, .rates, .rateOfMonth]
        case .targets: [.target, .scale]
        case .goal: [.goal, .rateOfMonth]
        case .others: []
        }
    }

    /// The reason for days off that it is about, or nil for another one.
    var reason: DayOff.Reason? {
        switch self {
        case .calendars(.vacation): .vacation
        case .calendars(.holidays), .titles(.holidays): .holiday
        case .titles(.sickness): .sickness
        case .calendars(.work), .calendars(.commute), .targets, .goal, .others: nil
        }
    }
}
