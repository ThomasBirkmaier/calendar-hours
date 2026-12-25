import HoursScreen

/// What stood above the strip before something else opened or closed.
///
/// The page no longer has it then, but the view needs it as long as it fades.
struct HomeMemory: Equatable {
    /// The other calendars.
    private(set) var others: OtherCalendars?
    private var rate: Step?

    /// Notes what the page has now, unless something stands in the place of the calendars.
    mutating func keep(_ figures: HomeFigures, beside open: Place.Open?) {
        if open?.hidesOthers != true { others = figures.others }
    }

    /// Notes what is open now.
    mutating func keep(_ open: Place.Open?) {
        rate = rate(with: open)
    }

    /// Returns the step of the days on site that are open, or of the last ones that were.
    func rate(with open: Place.Open?) -> Step? {
        open?.rate ?? rate
    }
}
