import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// A finger above the strip that moves through time.
struct SwipeTests {
    /// A way, the speed at its end and the number of periods by which it moves.
    struct Swipe {
        let way: Double
        let speed: Double
        let count: Int
    }

    private static let units = Period.Unit.allCases

    @Test(
        arguments: units,
        [
            Swipe(way: -90, speed: 0, count: 1), Swipe(way: 90, speed: 0, count: -1),
            Swipe(way: -21, speed: 0, count: 0), Swipe(way: -24, speed: 0, count: 1),
            Swipe(way: -10, speed: -170, count: 1), Swipe(way: -10, speed: -150, count: 0),
            // A finger that turns back takes the swipe back.
            Swipe(way: -90, speed: 400, count: 0),
        ],
    )
    func `a swipe above the strip moves by one period at most`(
        unit: Period.Unit,
        swipe: Swipe,
    ) {
        var screen = Screen.on()
        if unit != .week { screen.take(.tap(.hours(unit)), at: start - 9) }
        let before = screen.place.period(unit)
        screen.drag(along: .across, by: swipe.way, speed: swipe.speed)
        #expect(screen.place.period(unit) == before.advanced(by: swipe.count))
        #expect(screen.rests(soonAfter: start))
    }

    @Test(arguments: [(-280.0, 5.0), (112, -2), (-2_000, 8), (2_000, -8)])
    func `the strip goes on as fast as the finger that leaves it, up to a limit`(
        speed: Double,
        weeks: Double,
    ) {
        var screen = Screen.on()
        screen.drag(along: .across, by: speed / 100, speed: speed)
        #expect(abs(screen.motion.speed(of: .week, at: start + 0.1) - weeks) < 1e-6)
        #expect(screen.rests(soonAfter: start))
    }

    @Test
    func `the strip follows a swipe for one week and only a little further`() {
        var screen = Screen.on()
        let week = screen.pose(at: start).week
        screen.drag(.begins(.across), at: start)
        let ways = [-28.0, -56, -112, -5_000, 28]
            .map { way in
                screen.drag(.moves(way), at: start)
                return screen.motion.pose(at: start).week - week
            }
        #expect(ways[0] == 0.5 && ways[1] == 1 && ways[2] == 1.125 && ways[4] == -0.5)
        #expect(ways[3] > 1.24 && ways[3] < 1.25)
    }

    @Test
    func `a swipe above a strip that runs starts where the strip is seen`() {
        var screen = Screen.on()
        let first = Weeks.number(of: screen.today)
        screen.take(.visit(week: first + 6), at: start)
        let touch = start + 0.12
        let seen = screen.pose(at: touch).week
        screen.drag(.begins(.across), at: touch)
        #expect(abs(screen.pose(at: touch).week - seen) < 1e-6)
        #expect(seen.rounded() != seen)
        screen.drag(.moves(-90), at: touch)
        screen.drag(.ends(speed: 0), at: touch)
        #expect(Weeks.number(of: screen.place.day) == Int(seen.rounded()) + 1)
    }

    @Test
    func `a finger that swipes from year to year holds the cursor where it is seen`() {
        var screen = Screen.on()
        screen.take(.tap(.hours(.year)), at: start - 9)
        screen.take(.visit(week: Weeks.number(of: screen.today) - 20), at: start)
        let touch = start + 0.12
        let seen = screen.pose(at: touch).week
        screen.drag(.begins(.across), at: touch)
        screen.drag(.moves(-90), at: touch + 0.05)
        #expect(abs(screen.pose(at: touch + 0.05).week - seen) < 1e-6)
        screen.drag(.ends(speed: 0), at: touch + 0.05)
        #expect(screen.place.period(.year) == Period(.year, containing: Day(1, 7, 2_027)))
        #expect(screen.rests(soonAfter: touch + 0.05))
    }

    @Test(arguments: units, [0.12, 0.15, 0.2, 0.3])
    func `quick swipes one after the other each count`(unit: Period.Unit, pause: Double) {
        var screen = Screen.on()
        if unit != .week { screen.take(.tap(.hours(unit)), at: start - 9) }
        let first = screen.place.period(unit)
        for count in 1...8 {
            let moment = start + pause * Double(count)
            screen.drag(along: .across, by: -24, speed: -600, at: moment)
            #expect(screen.place.period(unit) == first.advanced(by: count))
        }
    }

    @Test(arguments: units, [0.02, 0.1, 0.2])
    func `a finger that the system takes away leaves the swipe before it`(
        unit: Period.Unit,
        after: Double,
    ) {
        var screen = Screen.on()
        if unit != .week { screen.take(.tap(.hours(unit)), at: start - 9) }
        screen.drag(along: .across, by: -80, speed: -1_000)
        let place = screen.place
        let touch = start + 0.1 + after
        screen.drag(.begins(.across), at: touch)
        screen.drag(.lost, at: touch)
        #expect(screen.place == place && screen.rests(soonAfter: touch))
    }
}
