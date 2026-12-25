import HoursScreen

/// What stood above the strip before something opened in its place.
///
/// The page no longer has it then, but the view needs it as long as it fades.
struct HomeMemory: Equatable {
    /// The other calendars.
    private(set) var others: OtherCalendars?

    /// Notes what the page has now.
    mutating func keep(_ figures: HomeFigures) {
        others = figures.others ?? others
    }
}
