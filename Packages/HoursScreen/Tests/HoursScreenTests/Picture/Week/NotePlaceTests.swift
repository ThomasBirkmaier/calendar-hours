import HoursCore
import Testing

@testable import HoursScreen

/// The places of what stands below the line of the week, with letters of 9.
struct NotePlaceTests {
    private var scenario = Scenario()
    private let monday = Day(12, 10, 2_026)
    private var next: Day { monday.advanced(by: 7) }
    private let hour = (440 - 20 - 86 - 28 - 20) / 42.4
    /// From the line of the week to the foot of the texts.
    private var foot: Double { Room.usual.rest.line + 34 }

    /// Returns the place of the note after a part of the way to the next week.
    private func place(at part: Double, opening: Double = 0) -> NotePlace? {
        let start = Pose.resting(on: monday).with(.opening, opening)
        let note = scenario.week(of: part < 0.5 ? monday : next).note
        return scenario.weekPicture(monday, next)
            .drawing(
                start.with(.week, start.week + part),
                in: .usual,
                note,
                width: Ruler.width(of:_:),
            )
            .note
    }

    @Test
    mutating func `a reason stands in the middle below its dot`() throws {
        try scenario.setTarget(36)
        scenario.addAllDay("Hiking", on: monday.advanced(by: 4)...monday.advanced(by: 4))
        let note = scenario.drawing().note
        #expect(note?.line == 0 && note?.texts.count == 1)
        // The target of the week has a day less.
        let dot = 20 + (28.8 + 3.6) * hour
        #expect(abs((note?.texts.first?.place.spot.left ?? 0) - dot + 27) < 0.001)
        #expect(note?.texts.first?.place.spot.top == foot && note?.texts.first?.width == 54)
    }

    @Test
    mutating func `the reason of three days begins at the first dot`() {
        scenario.addAllDay("Hiking", on: monday...monday.advanced(by: 2))
        let left = scenario.drawing().note?.texts.first?.place.spot.left ?? 0
        #expect(abs(left - 20 - 4 * hour + 3.5) < 0.001)
    }

    @Test
    mutating func `several reasons never cover each other and stay beside the days on site`() {
        for (index, title) in ["Hiking", "Moving", "Garden", "Dentist"].enumerated() {
            scenario.addAllDay(title, on: monday.advanced(by: index)...monday.advanced(by: index))
        }
        let note = scenario.drawing().note
        let texts = note?.texts ?? []
        #expect(texts.count == 4 && note?.line == 0)
        let gaps = zip(texts, texts.dropFirst())
            .map { text, other in
                other.place.spot.left - text.place.spot.left - text.width
            }
        #expect(gaps.allSatisfy { $0 > 9.999 } && (gaps.min() ?? 0) < 10.001)
        #expect((texts.last.map { $0.place.spot.left + $0.width } ?? 500) <= 306.001)
    }

    @Test
    mutating func `where not all have room, fewer stand beside the number of the others`() {
        scenario.addAllDay("Hiking", on: monday...monday.advanced(by: 2))
        for (index, title) in ["Moving", "Garden to dig"].enumerated() {
            let day = monday.advanced(by: index + 3)
            scenario.addAllDay(title, on: day...day)
        }
        // The last one would push the one before it away from its dot.
        #expect(scenario.drawing().note?.line == 1)
        #expect(scenario.drawing().note?.texts.count == 3)
    }

    @Test
    mutating func `a reason is not named where it would stand below another day`() throws {
        try scenario.setTarget(20)
        let titles = ["Moving to the coast", "Hiking"]
        for (index, title) in titles.enumerated() {
            scenario.addAllDay(title, on: monday.advanced(by: index)...monday.advanced(by: index))
        }
        // The first one is 171 wide and covers both dots, which are 27 apart.
        let note = scenario.drawing().note
        #expect(note?.line == 1 && note?.texts.map(\.width) == [171, 18])
        scenario.events = []
        for (index, title) in ["Tour", "Hike"].enumerated() {
            let day = monday.advanced(by: 3 * index)
            scenario.addAllDay(title, on: day...day)
        }
        #expect(scenario.drawing().note?.line == 0)
    }

    @Test
    mutating func `a single reason that is too long gets the whole width`() {
        let title = "A tour through all of the mountains that there are"
        scenario.addAllDay(title, on: monday.advanced(by: 4)...monday.advanced(by: 4))
        let text = scenario.drawing().note?.texts.first
        #expect(text?.place.spot.left == 20 && abs((text?.width ?? 0) - 286) < 0.001)
    }

    @Test
    mutating func `the reasons go with the line, and with their week`() {
        scenario.addAllDay("Hiking", on: monday...monday)
        scenario.addAllDay("Moving", on: next...next)
        let ways = [0, 0.03, 0.06].map { place(at: 0, opening: $0)?.texts.first?.place.opacity }
        #expect(ways == [1, 0.5, nil])
        let weeks = [0.2, 0.45, 0.55, 0.9].map { place(at: $0) }
        #expect(weeks[1] == nil && weeks[2] == nil)
        for week in [weeks[0], weeks[3]] {
            let opacity = week?.texts.first?.place.opacity ?? 0
            #expect(opacity > 0 && opacity < 1)
        }
    }

    @Test
    func `the note of empty weeks stays from one to the other and rises as the week opens`() {
        #expect(
            [0, 0.3, 0.5, 0.7].map { place(at: $0)?.texts.first?.place.opacity } == [1, 1, 1, 1]
        )
        let ways = [0, 0.5, 1].compactMap { place(at: 0, opening: $0)?.texts.first?.place }
        #expect(ways.map(\.opacity) == [1, 1, 1] && ways.first?.spot.top == foot)
        #expect(abs((ways.last?.spot.top ?? 0) - Room.usual.open.figure - 29) < 0.001)
        #expect(ways[0].spot.left == 20 && ways[0].tone == .soft)
        #expect(abs((place(at: 0)?.texts.first?.width ?? 0) - 286) < 0.001)
    }

    @Test
    mutating func `the note of an empty week goes away beside a week with work`() {
        scenario.addOrdinaryDays(next...next.advanced(by: 4))
        let opacities = [0, 0.225, 0.449].map { place(at: $0)?.texts.first?.place.opacity ?? 0 }
        #expect(opacities[0] == 1 && abs(opacities[1] - 0.5) < 0.001 && opacities[2] < 0.01)
    }

    @Test
    func `the note of an empty week goes away before a week that has not been read`() {
        let start = Pose.resting(on: monday)
        let note = scenario.week().note
        let seen = [0, 0.225, 0.45]
            .map { part in
                scenario.weekPicture(monday)
                    .drawing(
                        start.with(.week, start.week + part),
                        in: .usual,
                        note,
                        width: Ruler.width(of:_:),
                    )
                    .note?
                    .texts.first?
                    .place.opacity ?? 0
            }
        #expect(seen[0] == 1 && abs(seen[1] - 0.5) < 0.001 && seen[2] < 0.001)
    }

    @Test
    mutating func `what is missing is said below the line of every week, and not while it is open`()
    {
        scenario.access = .denied
        #expect([0, 0.5, 0.9].map { place(at: $0)?.texts.first?.place.opacity } == [1, 1, 1])
        // The days on site are unknown as well, so it has the whole width.
        #expect(place(at: 0)?.texts.first?.width == 400)
        // The calendars may still be known although nobody may read them any more.
        let cause = scenario.week().note
        for hasEvents in [false, true] {
            var known = Scenario()
            if hasEvents { known.addOrdinaryDays(monday...monday.advanced(by: 4)) }
            let notes = [0, 0.08, 0.16]
                .map { opening in
                    known.weekPicture()
                        .drawing(
                            .resting().with(.opening, opening),
                            in: .usual,
                            cause,
                            width: Ruler.width(of:_:),
                        )
                        .note
                }
            #expect(notes.map { $0?.texts.first?.place.opacity } == [1, 0.5, nil])
        }
    }
}
