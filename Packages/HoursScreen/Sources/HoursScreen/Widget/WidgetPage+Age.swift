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
        if day == moment.today {
            return SpokenText(text: words([time]), spoken: words([time]))
        }
        if Period(.week, containing: day).days.contains(moment.today) {
            let name = day.weekday.name
            return SpokenText(
                text: words([Wording.Dates.short(name), time]),
                spoken: words([name, time]),
            )
        }
        return SpokenText(
            text: words([formats.dates.date(day), time]),
            spoken: words([formats.dates.spoken(day), time]),
        )
    }
}
