import HoursScreen

extension OtherCalendars {
    /// Whether a tap on their line opens the list, in which another one can be chosen.
    var leadsToList: Bool { if case .tap(.others) = step { true } else { false } }
}
