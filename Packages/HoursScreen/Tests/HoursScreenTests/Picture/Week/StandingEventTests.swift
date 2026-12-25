import HoursCore
import Testing

@testable import HoursScreen

/// Which event lies at a spot, for a pointer and a click.
struct StandingEventTests {
    private static let tuesday = Day(13, 10, 2_026)

    private var scenario = Scenario()

    init() {
        scenario.addCommute(on: Self.tuesday)
        scenario.add("Focus", on: Self.tuesday, at(9)..<at(12))
        scenario.add("Call", on: Self.tuesday, at(10)..<at(10, 30))
        scenario.calendars.append("Training")
        scenario.add("Run", on: Self.tuesday, at(18)..<at(19), in: "Training")
    }

    /// Returns the event at a time of this Tuesday, some points further to the right and below the
    /// middle of its row.
    private func event(
        at hour: Double,
        right: Double = 0,
        below: Double = 0,
        _ open: Place.Open? = nil,
        in room: Room = .window(1_120),
    ) -> Int? {
        let drawing = scenario.window(room, open)
        guard let row = drawing.rows.first(where: { $0.id == Self.tuesday }) else { return nil }
        let (start, end) = (row.weekday.spot.left + 68, row.hours.spot.left - 58)
        let left = start + (hour - 7) * (end - start) / 14 + right
        let event = drawing.event(at: Spot(left: left, top: row.box.level + below))
        #expect(event == nil || event?.day == Self.tuesday)
        return event?.position
    }

    @Test
    func `an event is found in the whole height of its row, and a little beside it`() {
        #expect(event(at: 7.5) == 0 && event(at: 9.5) == 1 && event(at: 11) == 1)
        #expect(event(at: 11, below: 17) == 1 && event(at: 11, below: 60) == nil)
        #expect(event(at: 12, right: 2.5) == 1 && event(at: 12, right: 4) == nil)
        #expect(event(at: 9, right: -2.5) == 1 && event(at: 9, right: -4) == nil)
    }

    @Test
    func `where several lie on another, the shorter one is found`() {
        #expect(event(at: 10.2) == 2)
    }

    @Test
    func `the events are those of the calendar that is seen`() {
        let open = Place.Open.other(CalendarID("Training"), .week)
        #expect(event(at: 18.5) == nil && event(at: 18.5, open) == 0)
        #expect(event(at: 11, open) == nil)
        // On the way there no event can be read yet.
        let pose = Pose.resting(open, in: .sheet).with(.calendar, 0.6)
        let drawing = scenario.drawing(pose, in: .window(1_120))
        let row = drawing.rows.first { $0.id == Self.tuesday }
        let spots = stride(from: 100.0, to: 700, by: 5)
            .map { Spot(left: $0, top: row?.box.level ?? 0) }
        #expect(spots.allSatisfy { drawing.event(at: $0) == nil })
    }

    @Test
    mutating func `on the way to a page an event is found only where its block or line stands`() {
        scenario.add("Review", on: Self.tuesday, at(19, 45)..<at(20, 30))
        let draw = scenario.drawings(in: .window(860))
        var found: Set<Int> = []
        for page in stride(from: 0.5, through: 1, by: 0.01) {
            let drawing = draw(.resting(on: Self.tuesday).with(.page, page))
            let marks = drawing.marks.filter { $0.tone == .site && $0.opacity > 0.5 }.map(\.bounds)
            // The call lies within the block of the focus.
            let places = drawing.rows.flatMap(\.events).filter { $0.event.position != 2 }
            for place in places {
                let isThere = marks.contains { mark in
                    abs(mark.left - place.span.lowerBound) < 1
                        && abs(mark.right - place.span.upperBound) < 1
                }
                #expect(isThere, "\(page) \(place.event.position)")
            }
            found.insert(places.count)
        }
        #expect(found == [0, 3])
    }

    @Test
    func `in the column a row is the day as a whole`() {
        let column = Room.window(440)
        #expect(event(at: 11, .hours(.week), in: column) == nil)
    }
}
