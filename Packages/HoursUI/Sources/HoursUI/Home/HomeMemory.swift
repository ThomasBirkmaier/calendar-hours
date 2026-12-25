import HoursScreen

/// What stood above the strip before something opened in its place.
///
/// The page no longer has it then, but the view needs it as long as it fades.
struct HomeMemory: Equatable {
    /// The other calendars.
    private(set) var others: OtherCalendars?
    private var note: WeekPage.Note?
    private var week: PeriodName?

    /// Notes what the page has now.
    mutating func keep(_ figures: HomeFigures) {
        others = figures.others ?? others
        if case .empty = figures.week.note {
            (note, week) = (figures.week.note, figures.week.name)
        }
    }

    /// Returns the words below the line of a week.
    ///
    /// Words of another week say nothing about this one.
    func note(of page: WeekPage, opening: Double) -> WeekPage.Note? {
        if page.note == nil, opening > 0, page.name == week { note } else { page.note }
    }
}
