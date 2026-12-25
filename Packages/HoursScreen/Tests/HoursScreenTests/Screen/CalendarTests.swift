import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// How one calendar comes onto the strip, gives way to another one and goes.
struct CalendarTests {
    private static let training = CalendarID("Training")
    private static let study = CalendarID("Study")

    private var scenario = Scenario()
    private let picture: StripPicture

    /// Creates 6 hours of the one and 9 of the other calendar in the present week.
    init() {
        scenario.calendars += ["Training", "Study"]
        scenario.add("Ride", on: scenario.today, at(9)..<at(15), in: "Training")
        scenario.add("Course", on: scenario.today, at(9)..<at(18), in: "Study")
        picture = scenario.picture
    }

    private func screen() -> Screen {
        var screen = Screen.on(scenario.today)
        screen.fit(picture, at: .distantPast)
        return screen
    }

    /// Returns how much of the height of the strip the block of the present week takes, because the
    /// strip makes room for the events meanwhile.
    private func height(on screen: Screen, after seconds: Double) -> Double {
        let scale = screen.scale(at: start + seconds)
        let block = CalendarPicture(weeks: picture.hours(in: scale.pose), scale: scale)
            .block(of: Weeks.number(of: scenario.today), Nearness(scale.pose, isOnGlass: true))
        return (block?.block?.height ?? 0) / (scale.frame.height - Design.Calendar.head)
    }

    @Test
    func `a calendar comes onto the strip out of the line and goes back into it`() {
        var screen = screen()
        #expect(screen.pose(at: start).calendars == .empty)
        screen.take(.tap(.other(Self.training, .week)), at: start)
        let way = screen.pose(at: start + 0.1)
        #expect(0 < way.calendar && way.calendar < 0.5 && way.shownCalendar == nil)
        #expect(way.calendars.named == Self.training && way.calendarHours == 6)
        let rest = screen.pose(at: start + 2)
        #expect(rest.calendar == 1 && rest.shownCalendar == Self.training && !rest.hasDates)
        #expect(rest.calendars == CalendarMix(of: Self.training))
        let coming = (0...120).map { height(on: screen, after: Double($0) * frame) }
        #expect(coming[0] == 0 && zip(coming, coming.dropFirst()).allSatisfy { $0 <= $1 })
        // The block has come as far as the calendar.
        let part = way.calendar * way.calendars.whole
        #expect(abs(height(on: screen, after: 0.1) - part * coming[120]) < 0.001)
        screen.take(.tap(.other(Self.training, .week)), at: start + 2)
        let going = (0...120).map { height(on: screen, after: 2 + Double($0) * frame) }
        #expect(abs(going[0] - coming[120]) < 0.001 && going[120] == 0)
        #expect(zip(going, going.dropFirst()).allSatisfy { $0 >= $1 })
        #expect(screen.pose(at: start + 2.1).calendars == CalendarMix(of: Self.training))
        #expect(screen.pose(at: start + 2.1).calendarHours == 6)
        #expect(screen.pose(at: start + 4).calendars == .empty)
    }

    @Test
    func `the height of the longest week stays while another calendar takes the strip`() {
        var screen = screen()
        screen.take(.tap(.other(Self.training, .week)), at: start - 9)
        screen.take(.tap(.other(Self.study, .week)), at: start)
        let week = Weeks.number(of: scenario.today)
        let hours = (0...120)
            .map { step in
                let scale = screen.scale(at: start + Double(step) * frame)
                #expect(scale.pose.calendar == 1 && scale.pose.shownCalendar == Self.study)
                let hours = picture.calendars.weeks[week]?.sum(in: scale.pose.calendars)
                return (hours ?? 0) / scale.pose.calendarHours
            }
        // Both are the longest week of their calendar, so the block keeps its height.
        #expect(hours.allSatisfy { abs($0 - 1) < 1e-3 })
        #expect(screen.pose(at: start + 2).calendarHours == 9)
    }

    @Test
    func `one that is opened while another one goes takes its place on the way`() {
        var screen = screen()
        screen.take(.tap(.other(Self.training, .week)), at: start - 9)
        screen.take(.tap(.hours(.month)), at: start)
        screen.take(.tap(.other(Self.study, .month)), at: start + 0.1)
        let pose = screen.pose(at: start + 0.1)
        #expect(pose.calendar > 0.5 && pose.calendar < 1)
        #expect(pose.calendars.named == Self.study && pose.calendars.parts == [Self.training: 1])
        // After it has gone, the next one comes out of the line and not from its heights.
        screen.take(.tap(.hours(.month)), at: start + 3)
        screen.take(.tap(.other(Self.training, .month)), at: start + 6)
        let next = screen.pose(at: start + 6.1)
        #expect(Array(next.calendars.parts.keys) == [Self.training] && next.calendarHours == 6)
    }

    @Test
    mutating func `another reading with a longer week lets the blocks go to new heights`() {
        var screen = screen()
        screen.take(.tap(.other(Self.training, .week)), at: start - 9)
        scenario.add("Ride", on: scenario.today.advanced(by: 9), at(8)..<at(20), in: "Training")
        screen.fit(scenario.picture, at: start)
        let heights = [0, 0.1, 2].map { screen.pose(at: start + $0).calendarHours }
        #expect(heights[0] == 6 && 6 < heights[1] && heights[1] < 12 && heights[2] == 12)
        // One without events takes no more than the least height.
        screen.take(.tap(.other(CalendarID("Errands"), .week)), at: start + 3)
        #expect(screen.pose(at: start + 6).calendarHours == 2)
    }

    @Test
    func `the block of a week grows with its first reading and sinks when it is not known`() {
        let here = Weeks.number(of: scenario.today)
        let (facts, scale) = (scenario.facts, scenario.scale(nil))
        let pictures = [here, here + 9]
            .map { StripPicture([:], CalendarWeeks([$0], facts), facts, .british) }
        let change = pictures[1].replacing(pictures[0], on: scale)
        let hours = [0, 0.5, 1]
            .map { change.hours(in: scale.pose.with(.renewal, $0))[here]?.hours[Self.study] }
        #expect(hours == [9, 4.5, nil])
        let back = pictures[0].replacing(pictures[1], on: scale)
        let growing = [0, 0.5, 1]
            .map { back.hours(in: scale.pose.with(.renewal, $0))[here]?.hours[Self.study] ?? 0 }
        #expect(growing == [0, 4.5, 9])
    }

    @Test(arguments: [Period.Unit.month, .year])
    mutating func `strip and page both leave a calendar that gets a role on another device`(
        unit: Period.Unit
    ) throws {
        var screen = screen()
        screen.take(.tap(.other(Self.training, unit)), at: start - 9)
        let before = screen.pose(at: start)
        scenario.assign(.work, to: "Training")
        screen.follow(scenario.facts, at: start)
        screen.fit(scenario.picture, at: start)
        #expect(screen.place.open == .hours(unit) && screen.restsFrom(at: start) > start)
        let after = screen.pose(at: start + 2)
        #expect(after.calendar == 0 && after.week == before.week && after.zoom == before.zoom)
        let scale = screen.scale(at: start + 2)
        let figures = scenario.picture.runner(on: scale).months.compactMap(\.figure)
        let texts = (scenario.picture.labels(on: scale) + figures).map(\.label?.texts.first)
        let page = scenario.home(on: screen, at: start + 2).figures
        let parts = try #require(page?.parts?.content).map(\.value.text)
        #expect(texts.filter { $0 != "–" } == ["6"] && parts.filter { $0 != "–" } == ["6"])
    }

    @Test
    func `with less motion a calendar is there at once`() {
        var screen = screen()
        screen.reducesMotion = true
        screen.take(.tap(.other(Self.training, .week)), at: start)
        screen.take(.tap(.other(Self.study, .week)), at: start)
        let pose = screen.pose(at: start)
        #expect(pose.calendar == 1 && pose.calendars == CalendarMix(of: Self.study))
        #expect(pose.calendarHours == 9 && screen.restsFrom(at: start) == .distantPast)
    }
}
