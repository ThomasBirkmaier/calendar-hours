/// The lists of titles that the user puts together from the titles of the events.
public enum TitleList: String, CaseIterable, Sendable {
    /// Titles that mean commute time.
    case commute
    /// Titles that mean sickness.
    case sickness
    /// Titles of holidays on which no work has to be done.
    case holidays
}
