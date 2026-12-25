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
    /// For how much the line has room without days on site.
    let room: LineRoom
    /// The room of its rows, which it may share with the same week of a calendar.
    var frame: RowFrame
    /// The name of the calendar whose events they are, or nil for the work.
    let calendar: MeasuredText?

    /// Creates the week, or nil when none of the two has been read.
    ///
    /// Next to one that has not been read, a week goes away or comes as if the other one had no
    /// day.
    init?(_ last: WeekAtRest?, _ next: WeekAtRest?, _ change: WeekChange) {
        guard let start = last ?? next, let end = next ?? last else { return nil }
        self.change = change
        days = Weekday.allCases.map(\.rawValue)
            .map { DayMix(last?.days[$0], next?.days[$0], change) }
        target = (last?.target ?? 0).mixed(with: next?.target ?? 0, change.part)
        targetSeen = (last?.targetSeen ?? 0).mixed(with: next?.targetSeen ?? 0, change.part)
            .part(of: Design.WeekChange.comes)
        restSeen = (last?.restSeen ?? 0).mixed(with: next?.restSeen ?? 0, change.part)
            .part(of: Design.WeekChange.comes)
        room = start.room.mixed(with: end.room, change.part)
        calendar = start.calendar
        frame = (last?.frame ?? end.frame.unread)
            .mixed(with: next?.frame ?? start.frame.unread, change)
    }
}

extension WeekMix {
    /// Creates the week with the events that are seen now, or nil when it has not been read.
    ///
    /// Only one calendar is ever seen in the rows. The others have a say in the room for each day
    /// and in the times of day above them, so both go evenly from one to the next.
    ///
    /// - Parameters:
    ///   - pairs: The weeks of the work and of each calendar on the way.
    ///   - change: The way of the strip from week to week.
    ///   - space: Where they stand.
    init?(_ pairs: [WeekPair], _ change: WeekChange, in space: WeekSpace) {
        let weeks = pairs.compactMap { pair in
            Self(pair.last, pair.next, change).map { (source: pair.source, week: $0) }
        }
        let frames = weeks.map { (frame: $0.week.frame, part: $0.source.part) }
        guard let frame = RowFrame(shared: frames),
            let shown = weeks.first(where: { $0.source == space.source })
        else { return nil }
        self = shown.week
        self.frame = frame
    }
}
