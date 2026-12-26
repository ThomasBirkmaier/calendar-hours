import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// How the times and the name of an event come and go.
struct EventFadeTests {
    private let first = DayEvent(day: Day(13, 10, 2_026), position: 0)
    private let second = DayEvent(day: Day(14, 10, 2_026), position: 1)

    /// Returns how much is seen of an event at some seconds after the start, or 0 when it is
    /// another one that is seen.
    private func seen(_ event: DayEvent, of fade: EventFade, after seconds: Double) -> Double {
        let reading = fade.reading(at: start + seconds)
        return reading?.event == event ? reading?.seen ?? 0 : 0
    }

    @Test
    func `without an event there is nothing to read`() {
        var fade = EventFade()
        fade.read(nil, at: start)
        #expect(fade == EventFade() && fade.reading(at: start) == nil)
        #expect(fade.restsFrom(at: start) == .distantPast)
    }

    @Test
    func `an event comes and goes in a quarter of a second`() {
        var fade = EventFade()
        fade.read(first, at: start)
        let parts = [0, 0.03, 0.06, 0.12, 0.24].map { seen(first, of: fade, after: $0) }
        #expect(parts == parts.sorted() && parts[0] == 0 && parts[3] > 0.8 && parts[4] > 0.98)
        #expect(fade.restsFrom(at: start) < start + 0.5)
        #expect(fade.reading(at: start + 1) == EventReading(first, seen: 1))
        fade.read(nil, at: start + 1)
        #expect(abs(seen(first, of: fade, after: 1.06) + parts[2] - 1) < 1e-9)
        #expect(fade.reading(at: start + 2) == nil)
        #expect(fade.restsFrom(at: start + 2) == .distantPast)
    }

    @Test
    func `the next event comes only when the last one has gone`() {
        var fade = EventFade()
        fade.read(first, at: start)
        fade.read(second, at: start + 1)
        let moments = (0...60).map { 1 + Double($0) / 100 }
        let going = moments.map { seen(first, of: fade, after: $0) }
        let coming = moments.map { seen(second, of: fade, after: $0) }
        #expect(going.first == 1 && going == going.sorted(by: >) && going.last == 0)
        #expect(coming.first == 0 && coming == coming.sorted() && coming[40] > 0.98)
        #expect(zip(going, coming).allSatisfy { $0 == 0 || $1 == 0 })
        // Neither of them jumps.
        #expect(zip(going, going.dropFirst()).allSatisfy { $0 - $1 < 0.3 })
        #expect(zip(coming, coming.dropFirst()).allSatisfy { $1 - $0 < 0.3 })
    }

    @Test
    func `on its way it turns from what is seen, to the same event and to another one`() {
        var fade = EventFade()
        fade.read(first, at: start)
        fade.read(nil, at: start + 1)
        let left = seen(first, of: fade, after: 1.05)
        #expect(left > 0.3 && left < 0.7)
        var back = fade
        back.read(first, at: start + 1.05)
        #expect(abs(seen(first, of: back, after: 1.05) - left) < 1e-9)
        #expect(seen(first, of: back, after: 1.1) > left)
        #expect(back.reading(at: start + 2) == EventReading(first, seen: 1))
        fade.read(second, at: start + 1.05)
        #expect(abs(seen(first, of: fade, after: 1.05) - left) < 1e-9)
        #expect(seen(first, of: fade, after: 1.07) < left)
        #expect(fade.reading(at: start + 2) == EventReading(second, seen: 1))
    }

    @Test
    func `the same event again changes nothing`() {
        var fade = EventFade()
        fade.read(first, at: start)
        let last = fade
        fade.read(first, at: start + 0.1)
        #expect(fade == last)
    }
}
