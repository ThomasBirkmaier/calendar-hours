extension HomeMeasures {
    /// The parts of the ways on which the line of the other calendars goes: into the open week, to
    /// the settings and to the days on site.
    private static let goesForWeek = 0.0...0.18
    private static let goesForSettings = 0.0...0.25
    private static let goesForDays = 0.0...0.4

    /// How much is seen of the line of the other calendars, from 0 to 1.
    var strengthOfOthers: Double {
        opening.rest(of: Self.goesForWeek) * settings.rest(of: Self.goesForSettings)
            * share.rest(of: Self.goesForDays)
    }
}
