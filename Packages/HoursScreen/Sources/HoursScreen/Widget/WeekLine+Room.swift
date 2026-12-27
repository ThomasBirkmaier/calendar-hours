import HoursCore

extension WeekLine {
    /// The hours for which a line has room where nothing else asks for more or for less.
    static var usualRoom: Duration { .hours(Design.WeekLine.leastHours) }

    /// Returns the hours for which the lines of some weeks have room, so that the same hours are
    /// equally long in all of them.
    static func room(for weeks: [Period], _ facts: Facts) -> Duration {
        weeks.compactMap { facts.summary(of: $0).content }
            .flatMap { [$0.actual, $0.target] }
            .compactMap(\.self)
            .reduce(usualRoom, max)
    }
}
