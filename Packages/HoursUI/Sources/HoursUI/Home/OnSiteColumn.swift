import HoursScreen

/// What stands in the column of days on site beside the hours.
struct OnSiteColumn: Equatable {
    /// The words above the rate of the week.
    let title: String
    /// The days on site of the week.
    let week: OnSiteFigures
    /// Those of the month and of the year.
    let month: OnSiteFigures?
    let year: OnSiteFigures?

    /// Creates the column of the home screen, or nil when there is none.
    ///
    /// There is none for somebody who does not use days on site, and none while a calendar is
    /// missing.
    init?(of figures: HomeFigures) {
        guard let words = figures.week.rateTitle, let figure = figures.week.onSite else {
            return nil
        }
        title = words
        week = figure
        month = figures.month.onSite
        year = figures.year.onSite
    }
}
