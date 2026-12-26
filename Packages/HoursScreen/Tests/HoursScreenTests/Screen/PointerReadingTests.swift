import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// How what a pointer reads comes and goes.
struct PointerReadingTests {
    private let day = Pointed.day(Day(13, 10, 2_026))

    @Test
    func `a pointer that has read nothing has nothing to show`() {
        var reading = PointerReading()
        reading.read(nil, at: start)
        #expect(reading == PointerReading() && reading.restsFrom(at: start) == .distantPast)
        let seen = reading.seen(at: start)
        #expect(seen.last == nil && seen.parts.isEmpty && seen.label == 0)
    }

    @Test
    func `what it reads comes and goes in a quarter of a second`() {
        var reading = PointerReading()
        reading.read(day, at: start)
        #expect(reading.seen(at: start).label == 0)
        let parts = [0.03, 0.06, 0.12, 0.24].compactMap { reading.seen(at: start + $0).parts[day] }
        #expect(parts == parts.sorted() && parts[0] < 0.2 && parts[2] > 0.8 && parts[3] > 0.98)
        #expect(reading.restsFrom(at: start) < start + 0.5)
        reading.read(nil, at: start + 1)
        let going = reading.seen(at: start + 1.06)
        #expect(going.last == day && abs(going.label + parts[1] - 1) < 1e-9)
        #expect(reading.seen(at: start + 1.12).label < 0.2)
        #expect(reading.seen(at: start + 2).parts.isEmpty)
        #expect(reading.restsFrom(at: start + 2) == .distantPast)
    }

    @Test
    func `the label goes to the next week at once, and only the tones change on the way`() {
        var reading = PointerReading()
        let weeks = (1...4).map(Pointed.week)
        for (index, week) in weeks.enumerated() {
            reading.read(week, at: start + 0.05 * Double(index))
        }
        let end = start + 0.15
        let seen = reading.seen(at: end + 0.06)
        #expect(seen.last == weeks[3] && Set(seen.parts.keys) == Set(weeks))
        var alone = PointerReading()
        alone.read(weeks[0], at: start)
        #expect(abs(seen.label - alone.seen(at: end + 0.06).label) < 1e-9)
        // The same answer again changes nothing.
        let last = reading
        reading.read(weeks[3], at: end + 0.06)
        #expect(reading == last)
        reading.read(weeks[0], at: end + 3)
        #expect(Set(reading.seen(at: end + 3.1).parts.keys) == [weeks[0], weeks[3]])
        #expect(reading.seen(at: end + 6).parts == [weeks[0]: 1])
    }

    @Test
    func `a week that is read again before it has gone comes back from where it is`() {
        var reading = PointerReading()
        reading.read(day, at: start)
        reading.read(nil, at: start + 1)
        let before = reading.seen(at: start + 1.05).label
        reading.read(day, at: start + 1.05)
        #expect(before > 0.3 && abs(reading.seen(at: start + 1.05).label - before) < 1e-9)
        #expect(reading.seen(at: start + 3).label == 1)
    }
}
