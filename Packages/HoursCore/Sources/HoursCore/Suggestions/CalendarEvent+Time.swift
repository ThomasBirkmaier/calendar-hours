import Foundation

extension CalendarEvent {
    /// The start of a timed event, or nil for an all-day event.
    var start: Date? {
        if case .timed(let time) = time { time.start } else { nil }
    }

    /// Returns the days of a range that an all-day event takes, or none for a timed event.
    func wholeDays(in range: ClosedRange<Day>) -> [Day] {
        guard case .allDay(let days) = time, days.overlaps(range) else { return [] }
        return Array(days.clamped(to: range))
    }
}
