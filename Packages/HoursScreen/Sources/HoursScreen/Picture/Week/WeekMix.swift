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
    let frame: RowFrame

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
        frame = (last?.frame ?? end.frame.unread)
            .mixed(with: next?.frame ?? start.frame.unread, change)
    }
}
