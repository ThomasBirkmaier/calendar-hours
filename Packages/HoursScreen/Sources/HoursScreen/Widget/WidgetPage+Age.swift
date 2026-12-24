import HoursCore

extension WidgetPage {
    /// Returns when the calendars were read, such as “As of 14:20”.
    ///
    /// The time of another day has its weekday. An entry can stay until the end of its week, so
    /// from the next week on the date stands there, as the same weekday comes again.
    static func age(of snapshot: Snapshot, _ facts: Facts, _ formats: Formats) -> SpokenText {
        let moment = facts.moment
        let day = moment.clock.day(of: snapshot.time)
        let time = formats.times.time(snapshot.time, clock: moment.clock)
        let words = Wording.Widgets.asOf
        guard day != moment.today else { return SpokenText(words(time)) }
        let isInThisWeek = Period(.week, containing: day).days.contains(moment.today)
        let name = isInThisWeek ? day.weekday.shortName : formats.dates.date(day)
        let spokenName = isInThisWeek ? day.weekday.name : formats.dates.spoken(day)
        return SpokenText(
            text: words(Wording.Days.time(time, on: name)),
            spoken: words(Wording.Days.time(time, on: spokenName)),
        )
    }
}
