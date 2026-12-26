import HoursScreen

extension HomeMeasures {
    /// The parts of the ways on which the line of the other calendars goes: into the open week, to
    /// the settings and to the days on site.
    private static let goesForWeek = 0.0...0.18
    private static let goesForSettings = 0.0...0.25
    private static let goesForDays = 0.0...0.4
    /// The part of the way to the titles of a calendar on which the line comes after the list.
    private static let comesAfterList = 0.6...0.9
    /// The part of the way into a month or a year on which the line comes when only the work stands
    /// in it.
    private static let comesForWork = 0.6...1.0

    /// The hairlines above the other calendars: one above their line or their list, and on a sheet
    /// one above each row of their places.
    var linesOfOthers: [Double] {
        places.isEmpty ? [heights.others] : Set(places.map(\.top)).sorted()
    }

    /// How much what covers the row of the other calendars leaves of it, from 0 to 1, also while it
    /// goes to another place.
    var strengthOfOthers: Double {
        opening.rest(of: Self.goesForWeek) * settings.rest(of: Self.goesForSettings)
            * share.rest(of: Self.goesForDays) * heights.othersSeen
    }

    /// How much is seen of the line while the titles of a calendar take the place of the list.
    var strengthOfLineAfterList: Double { events.part(of: Self.comesAfterList) }

    /// Returns how much is seen of the line with the period and some calendars, from 0 to 1.
    ///
    /// Without other calendars it has only the word for the work, so it comes and goes with the
    /// open month or year. An open list keeps its header also in a year without any of them.
    ///
    /// - Parameter others: What stands on the screen, or nil once nothing does.
    /// - Returns: The strength.
    func strengthOfLine(of others: OtherCalendars?) -> Double {
        guard let others, others.all.isEmpty, others.closing == nil else {
            return strengthOfOthers
        }
        return strengthOfOthers * periodOpen.part(of: Self.comesForWork)
    }
}
