import HoursCore
import Testing

@testable import HoursScreen

/// The event that is read where the days of the week always stand.
struct DayEventTests {
    private static let tuesday = Day(13, 10, 2_026)

    private let first = DayEvent(day: tuesday, position: 0)
    private let second = DayEvent(day: tuesday, position: 1)

    /// Returns a screen after some steps.
    private func screen(after steps: [Step], width: Double = 1_120) -> Screen {
        var screen = Screen.on(Day(14, 10, 2_026))
        screen.adapt(to: .window(width), at: start)
        for step in steps { screen.take(step, at: start) }
        return screen
    }

    @Test
    func `a click reads an event, one on another one takes it there and one on the same ends it`() {
        #expect(screen(after: [.event(first)]).place.event == first)
        #expect(screen(after: [.event(first), .event(second)]).place.event == second)
        #expect(screen(after: [.event(first), .event(first)]).place.event == nil)
        // Nothing else moves or opens.
        let read = screen(after: [.event(first)])
        #expect(read.place.open == nil && read.place.day == read.today)
        #expect(read.pose(at: start) == screen(after: []).pose(at: start))
    }

    @Test
    func `an event stays while something opens, and Escape ends it before all else`() {
        var screen = screen(after: [.event(first)])
        for target in [Place.Open.hours(.month), .attendance(.year), .hours(.week)] {
            screen.take(.tap(target), at: start)
            #expect(screen.place.event == first)
        }
        screen.take(.tap(.hours(.year)), at: start)
        screen.take(.back, at: start)
        #expect(screen.place.event == nil && screen.place.open == .hours(.year))
        screen.take(.back, at: start)
        #expect(screen.place.open == nil)
    }

    @Test
    func `the rules lie above an event and leave it`() {
        let screen = screen(after: [.event(first), .rules, .back])
        #expect(screen.place.event == first && !screen.place.showsRules)
    }

    @Test(
        arguments: [
            .move(1), .visit(week: 1_300), .hours(Day(7, 10, 2_026)),
            .tap(.other(CalendarID("Training"), .week)),
        ] as [Step]
    )
    func `an event ends with its week and with the calendar that it is from`(step: Step) {
        #expect(screen(after: [.event(first), step]).place.event == nil)
    }

    @Test
    func `an event stays with its week and its calendar`() {
        let training = Place.Open.other(CalendarID("Training"), .week)
        let steps: [Step] = [
            .visit(week: Weeks.number(of: Self.tuesday)), .today, .hours(Self.tuesday),
            .frame(.year), .frame(.week),
        ]
        #expect(screen(after: [.event(first)] + steps).place.event == first)
        let ofTraining = screen(after: [.tap(training), .event(second), .frame(.month)])
        #expect(ofTraining.place.event == second)
        #expect(screen(after: [.tap(training), .event(second), .back, .back]).place.event == nil)
    }

    @Test
    func `the keys go from one event of a day to the next and then to the first again`() {
        var screen = screen(after: [])
        let positions = (1...4)
            .map { _ in
                screen.take(.nextEvent(last: DayEvent(day: Self.tuesday, position: 2)), at: start)
                return screen.place.event?.position
            }
        #expect(positions == [0, 1, 2, 0])
        let wednesday = screen.today
        screen.take(.nextEvent(last: DayEvent(day: wednesday, position: 0)), at: start)
        screen.take(.nextEvent(last: DayEvent(day: wednesday, position: 0)), at: start)
        #expect(screen.place.event == DayEvent(day: wednesday, position: 0))
        screen.take(.nextEvent(last: DayEvent(day: Self.tuesday, position: -1)), at: start)
        #expect(screen.place.event?.day == wednesday)
    }

    @Test
    func `in the column an event shows those of its day`() {
        let column = screen(after: [.event(first)], width: 440)
        #expect(column.place.event == nil && column.place.shownDay == Self.tuesday)
        let next = screen(after: [.nextEvent(last: second)], width: 440)
        #expect(next.place == screen(after: [], width: 440).place)
    }

    @Test
    func `where the days stand their rows say all of it`() {
        let place = screen(after: [.day(Self.tuesday), .event(first), .day(Self.tuesday)]).place
        #expect(place.shownDay == nil && place.event == first)
    }

    @Test
    func `an event stays from page to sheet and ends in the column`() {
        var screen = screen(after: [.event(first)])
        screen.adapt(to: .window(756), at: start)
        #expect(screen.place.event == first)
        screen.adapt(to: .window(440), at: start)
        #expect(screen.place.event == nil)
    }
}
