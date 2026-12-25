import HoursCore

/// The week that is seen while the strip goes from one week to the next one.
///
/// At rest on a week it is that week.
struct WeekMix {
    let change: WeekChange
    /// The days from Monday to Sunday.
    let days: [DayMix]
    /// The target hours, which come from nothing or go there when only one of both weeks has some.
    let target: Double
    /// How much is seen of the mark at the target, and of the thin rest up to it.
    let targetSeen: Double
    let restSeen: Double
    /// The hours for which the lines of both weeks have room without days on site, each nil without
    /// a weekly target.
    private let wholes: (last: Double?, next: Double?)
    /// The scale of the times, which goes evenly from that of one week to that of the other.
    let scale: TimeScale
    /// The hours of the day that are written above the scale.
    let times: [WeekChange.Seen<WrittenHour>]
    /// How much is seen of the scale, which a week without an event does not have.
    let events: Double

    /// Creates the week, or nil when none of the two has been read.
    ///
    /// Next to one that has not been read, a week goes away or comes as if the other one had no
    /// day.
    init?(_ last: WeekAtRest?, _ next: WeekAtRest?, _ change: WeekChange) {
        guard let start = last ?? next, let end = next ?? last else { return nil }
        self.change = change
        days = Weekday.allCases.map { weekday in
            let number = weekday.rawValue
            return DayMix(last?.days[number], next?.days[number], weekday, change)
        }
        target = (last?.target ?? 0).mixed(with: next?.target ?? 0, change.part)
        targetSeen = (last?.targetSeen ?? 0).mixed(with: next?.targetSeen ?? 0, change.part)
            .part(of: Design.WeekChange.comes)
        restSeen = (last?.restSeen ?? 0).mixed(with: next?.restSeen ?? 0, change.part)
            .part(of: Design.WeekChange.comes)
        wholes = (start.whole, end.whole)
        scale = TimeScale(
            hours: start.scale.hours.lowerBound
                .mixed(
                    with: end.scale.hours.lowerBound,
                    change.part,
                )...start.scale.hours.upperBound
                .mixed(with: end.scale.hours.upperBound, change.part),
            places: start.scale.places,
        )
        let (before, after) = (last?.times ?? [], next?.times ?? [])
        times =
            before.flatMap { hour in change.seen(hour, after.first { $0 == hour }) }
            + after.filter { !before.contains($0) }.flatMap { change.seen(nil, $0) }
        events = change.seen(last?.hasEvents, next?.hasEvents) { $0 && $1 ? true : nil }
            .reduce(0) { $1.value ? max($0, $1.part) : $0 }
    }

    /// Returns the hours for which the line has room without days on site.
    ///
    /// A week without a weekly target has the scale of the strip, which has room for some hours.
    func whole(else strip: Double) -> Double {
        (wholes.last ?? strip).mixed(with: wholes.next ?? strip, change.part)
    }
}
