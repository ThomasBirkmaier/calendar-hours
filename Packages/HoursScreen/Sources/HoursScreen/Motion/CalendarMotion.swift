import Foundation
import HoursCore

/// The ways of the calendars on the strip from one to another.
///
/// Each calendar has a way of its own, and all of them take equally long. So the parts of all
/// together stay the same on every way, also when a third calendar is opened meanwhile.
struct CalendarMotion: Hashable {
    /// The calendar that was opened last, also after it has gone.
    private var named: CalendarID?
    private var tracks: [CalendarID: Track] = [:]

    /// Creates the motion that rests with a calendar or without one.
    init(at mix: CalendarMix) {
        named = mix.named
        tracks = mix.parts.mapValues(Track.init(at:))
    }

    /// Returns the calendars at a moment.
    func mix(at moment: Date) -> CalendarMix {
        let parts = tracks.mapValues { $0.state(at: moment).value }
        return CalendarMix(named: named, parts: parts.filter { $0.value > 0 })
    }

    /// Returns when all of them come to rest, or the distant past when they rest at a moment.
    func restsFrom(at moment: Date) -> Date {
        tracks.values.map { $0.restsFrom(at: moment) }.reduce(.distantPast, max)
    }

    /// Lets a calendar take the place of the others, or puts it there at once.
    ///
    /// One that is there or on its way there is left alone.
    mutating func show(_ calendar: CalendarID, at start: Date, atOnce isAtOnce: Bool) {
        guard isAtOnce || calendar != named else { return }
        named = calendar
        guard !isAtOnce else {
            tracks = [calendar: Track(at: 1)]
            return
        }
        // Those that have gone are not needed any more.
        tracks = tracks.filter { $0.value.state(at: start).value > 0 }
        for other in Set(tracks.keys).union([calendar]) {
            var track = tracks[other] ?? Track(at: 0)
            track.go(to: other == calendar ? 1 : 0, by: .betweenCalendars, at: start, speed: nil)
            tracks[other] = track
        }
    }
}
