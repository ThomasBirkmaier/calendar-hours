import HoursCore

/// Whose events the rows of the days hold: those of the work, or those of a calendar that has the
/// strip in its place.
struct RowSource: Hashable {
    /// The calendar, or nil for the work.
    let calendar: CalendarID?
    /// How much of the rows it has taken, from 0 to 1.
    ///
    /// The parts of all that take part are together 1, so the room of the rows goes evenly from
    /// one to the next.
    let part: Double

    /// How much is seen of its events, from 0 to 1.
    ///
    /// Those of the last one have gone before those of the next one come, so they never mix.
    var seen: Double { WeekChange(toCalendar: part).next }
    /// The tone of its blocks, because no other calendar tells on site from at home.
    var tone: Tone { calendar == nil ? .site : .soft }
}

extension Pose {
    /// The work, and behind it the calendars that take the rows from it or from each other.
    ///
    /// They have the rows only where the days always stand. On the way to the column the work is
    /// back before its days get into the line of the week.
    var rowSources: [RowSource] {
        let whole = calendar.clamped(to: 0...1) * page.part(of: Design.StandingDay.holdsCalendar)
        let others = calendars.parts
            .map { RowSource(calendar: $0, part: $1.clamped(to: 0...1) * whole) }
            .filter { $0.part > 0 }
            .sorted { ($0.calendar?.rawValue ?? "") < ($1.calendar?.rawValue ?? "") }
        let work = 1 - others.reduce(0) { $0 + $1.part }
        return [RowSource(calendar: nil, part: work.clamped(to: 0...1))] + others
    }

    /// Whose events are seen in the rows of the days, if any are.
    var rowSource: RowSource {
        let sources = rowSources
        return sources.dropFirst().reduce(sources[0]) { $1.part > $0.part ? $1 : $0 }
    }
}
