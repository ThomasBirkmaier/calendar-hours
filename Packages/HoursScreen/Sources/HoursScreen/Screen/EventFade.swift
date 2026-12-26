public import Foundation

/// The event that is read above the days that always stand, and how it comes and goes.
///
/// A window keeps it beside its `Screen`. An event has no place on the way to another one. So the
/// one that was read goes in the first half of the time, and the next one comes in the second.
public struct EventFade: Hashable, Sendable {
    private static let spring = Spring(duration: Design.Pointer.fades, bounce: 0)

    /// What goes, as it was seen at last.
    private var last: EventReading?
    /// What is read now, or comes.
    private var next: DayEvent?
    /// How far the present way has gone, from 0 to 1.
    private var way = Track(at: 1)

    /// The part of the way after which what goes has gone.
    private var turn: Double {
        guard last != nil else { return 0 }
        return next == nil ? 1 : 1.0.half
    }

    /// Creates it without an event.
    public init() {}

    /// Reads an event, or none any more.
    ///
    /// One that comes back before it has gone does so from what is still seen of it.
    public mutating func read(_ event: DayEvent?, at moment: Date) {
        guard event != next else { return }
        let seen = reading(at: moment)
        next = event
        if let seen, seen.event == event {
            last = nil
            way = Track(at: seen.seen)
        } else {
            last = seen
            way = Track(at: 0)
        }
        way.go(to: 1, by: Self.spring, at: moment, speed: nil)
    }

    /// Returns when the event has come or gone, or the distant past when nothing changes at a
    /// moment.
    public func restsFrom(at moment: Date) -> Date { way.restsFrom(at: moment) }

    /// Returns the event that is seen at a moment, or nil when none is.
    public func reading(at moment: Date) -> EventReading? {
        let part = way.state(at: moment).value.clamped(to: 0...1)
        if let last, part < turn {
            return EventReading(last.event, seen: last.seen * (1 - part / turn))
        }
        return next.map { EventReading($0, seen: turn < 1 ? part.part(of: turn...1) : 0) }
    }
}
