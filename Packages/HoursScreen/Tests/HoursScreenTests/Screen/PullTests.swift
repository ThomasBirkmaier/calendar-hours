import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// A finger above the strip that opens and closes the week.
struct PullTests {
    @Test(arguments: [true, false])
    func `the row of the month stays under the finger that pulls the week open`(
        countsDaysOnSite: Bool
    ) {
        var screen = Screen.on(Day(14, 10, 2_026), countsDaysOnSite ? .withCommute : .init())
        let rest = screen.room.rest.month.top
        let whole = screen.room.open(onSite: countsDaysOnSite ? 1 : 0).month.top - rest
        screen.drag(.begins(.down), at: start)
        for way in stride(from: 0.0, through: 160, by: 5) {
            screen.drag(.moves(way), at: start)
            let month = screen.room.heights(screen.pose(at: start)).month.top
            #expect(abs(month - rest - min(way, whole)) < 0.001)
        }
    }

    @Test(
        arguments: [false, true],
        [(0.3, 0.0), (0.36, 0), (0.64, 0), (0.7, 0), (0.05, 360), (0.95, -360)],
    )
    func `past a third or with speed the week opens or closes`(
        isOpen: Bool,
        pull: (part: Double, speed: Double),
    ) {
        var screen = Screen.on()
        if isOpen { screen.take(.tap(.hours(.week)), at: start - 9) }
        let way = (pull.part - (isOpen ? 1 : 0)) * screen.room.way(onSite: 1)
        screen.drag(along: .down, by: way, speed: pull.speed)
        let opens = pull.speed == 0 ? pull.part > (isOpen ? 0.67 : 0.33) : pull.speed > 0
        #expect(screen.place.open == (opens ? .hours(.week) : nil))
        #expect(screen.rests(soonAfter: start))
    }

    @Test(arguments: [200.0, -200, 3_000, -3_000])
    func `the week goes on as fast as the finger that leaves it, up to a limit`(speed: Double) {
        var screen = Screen.on()
        screen.drag(along: .down, by: 100, speed: speed)
        let ways = min(max(speed / screen.room.way(onSite: 1), -6), 6)
        #expect(abs(screen.motion.speed(of: .opening, at: start + 0.1) - ways) < 1e-6)
        #expect(screen.place.open == (speed > -350 ? .hours(.week) : nil))
    }

    @Test(arguments: [true, false], [0.04, 0.08, 0.12, 0.16, 0.2, 0.3])
    func `a slow finger turns a week on its way round only when it goes against it`(
        opens: Bool,
        after: Double,
    ) {
        var screen = Screen.on()
        if !opens { screen.take(.tap(.hours(.week)), at: start - 9) }
        screen.take(.tap(.hours(.week)), at: start)
        let way = opens ? 1.0 : -1
        var other = screen
        screen.drag(along: .down, by: 15 * way, speed: 200 * way, at: start + after)
        #expect(screen.place.open == (opens ? .hours(.week) : nil))
        other.drag(along: .down, by: -150 * way, speed: -200 * way, at: start + after)
        #expect(other.place.open == (opens ? nil : .hours(.week)))
    }

    @Test
    func `a week that a finger closes takes the events of its day along`() {
        var screen = Screen.on()
        screen.take(.tap(.hours(.week)), at: start - 9)
        screen.take(.day(screen.today), at: start - 9)
        screen.drag(along: .down, by: 5, speed: 0)
        #expect(screen.place.shownDay == screen.today)
        screen.drag(along: .down, by: -200, speed: 0, at: start + 9)
        #expect(screen.place == Place(today: screen.today))
    }

    @Test
    func `the events of a day go before a finger moves its row, and come back with it`() throws {
        let scenario = Scenario()
        var screen = Screen.on(scenario.today)
        screen.take(.tap(.hours(.week)), at: start - 9)
        screen.take(.day(scenario.today), at: start - 9)
        screen.drag(.begins(.down), at: start)
        for (part, isSeen) in [(0.95, true), (0.85, false), (0.4, false), (0.95, true)] {
            screen.drag(.moves((part - 1) * screen.room.way(onSite: 1)), at: start)
            let figures = try #require(scenario.home(on: screen, at: start).figures)
            #expect((figures.shownDay != nil) == isSeen)
            #expect(figures.week.days.content?.contains(where: \.isOpen) == isSeen)
            #expect(screen.place.shownDay == scenario.today)
        }
    }

    @Test(arguments: [0.05, 0.1, 0.2, 0.4])
    func `a week that is still opening is caught where it is seen`(after: Double) {
        var screen = Screen.on()
        screen.take(.tap(.hours(.week)), at: start)
        let touch = start + after
        let seen = screen.pose(at: touch).opening
        screen.drag(.begins(.down), at: touch)
        #expect(screen.pose(at: touch).opening == seen)
        screen.drag(.moves(-20), at: touch + 0.05)
        #expect(screen.pose(at: touch).opening < seen)
        screen.drag(.ends(speed: -900), at: touch + 0.05)
        #expect(screen.place.open == nil)
    }

    @Test
    func `the end of the momentum leaves the week in the hand that pulls it`() {
        var screen = Screen.on()
        screen.scroll(.touched(0), at: start)
        screen.scroll(.moved(10), at: start)
        screen.drag(.begins(.down), at: start)
        screen.drag(.moves(60), at: start)
        let seen = screen.pose(at: start).opening
        screen.scroll(.rested, at: start)
        #expect(screen.pose(at: start + 1).opening == seen)
        screen.drag(.moves(70), at: start + 1)
        #expect(screen.pose(at: start + 1).opening > seen)
        #expect(screen.pose(at: start + 2).week == Pose(at: screen.place).week)
    }

    @Test
    func `with less motion a finger that leaves finds everything there at once`() {
        var screen = Screen.on()
        screen.reducesMotion = true
        screen.drag(along: .down, by: 150, speed: 0)
        #expect(screen.pose(at: start).opening == 1)
        #expect(screen.restsFrom(at: start + 0.1) == .distantPast)
    }
}
