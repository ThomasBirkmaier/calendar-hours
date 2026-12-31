import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The way of the strip after a hand that no scroll view follows, as on a Mac.
struct ThrowTests {
    private static let opens: [Place.Open?] = [nil, .hours(.month), .hours(.year)]

    /// Returns a screen after the first reading, at rest.
    private func screen(open: Place.Open? = nil) -> Screen {
        var screen = Screen.on()
        if let open { screen.take(.tap(open), at: start - 9) }
        return screen
    }

    /// Moves the strip from afar and lets it go, with the reports of a hand of a Mac.
    private func hurl(_ screen: inout Screen, over way: Double, at speed: Double) {
        screen.scroll(.touched(0), at: start)
        screen.scroll(.lifted, at: start)
        screen.scroll(.moved(way), at: start)
        screen.scroll(.thrown(speed: speed), at: start)
        screen.scroll(.rested, at: start)
    }

    @Test(arguments: [-6_000.0, -900, -40, 0, 300, 2_500, 8_000], opens)
    func `a throw comes to rest on its own, and only once it is there nothing moves any more`(
        speed: Double,
        open: Place.Open?,
    ) {
        var screen = screen(open: open)
        hurl(&screen, over: speed / 60, at: speed)
        let end = screen.restsFrom(at: start)
        #expect(screen.pose(at: end).week == Double(Weeks.number(of: screen.place.day)))
        #expect(screen.pose(at: end) == Pose(at: screen.place, hours: screen.pose(at: end).hours))
        let places = (0...600).map { screen.pose(at: start + Double($0) * frame).weeksOfYear.first }
        let steps = zip(places, places.dropFirst()).map { $1 - $0 }
        // A year that is hardly moved goes back to where it was.
        let isShort = open == .hours(.year) && abs(speed) < 100
        #expect(isShort || steps.allSatisfy { $0 * speed >= -1e-9 }, "It never turns back")
    }

    @Test
    func `a throw sets out with the speed of the hand and only gets slower`() {
        var screen = screen()
        hurl(&screen, over: 0, at: 1_120)
        let first = screen.motion.speed(of: .week, at: start)
        // 1120 points are 20 weeks, and the way to a whole week changes this a little.
        #expect(abs(first - 20) < 1.5)
        let speeds = (0...60).map { screen.motion.speed(of: .week, at: start + Double($0) / 40) }
        #expect(zip(speeds, speeds.dropFirst()).allSatisfy(>))
    }

    @Test(arguments: opens)
    func `what is seen does not jump when the hand lets go`(open: Place.Open?) {
        for (way, speed) in [(20.0, 0.0), (90, 900), (-170, -2_400), (260, 300)] {
            var held = screen(open: open)
            held.scroll(.touched(0), at: start)
            held.scroll(.moved(way), at: start)
            let seen = held.pose(at: start)
            held.scroll(.thrown(speed: speed), at: start)
            let after = held.pose(at: start)
            #expect(abs(after.week - seen.week) < 1e-6)
            #expect(abs(after.firstWeek - seen.firstWeek) < 1e-6)
            #expect(abs(after.zoom - seen.zoom) < 1e-6)
        }
    }

    @Test(arguments: [-8_000.0, -1_500, 1_500, 8_000], [nil, .hours(.month)] as [Place.Open?])
    func `the figures tell of the week under the cursor in every frame of a throw`(
        speed: Double,
        open: Place.Open?,
    ) {
        var screen = screen(open: open)
        hurl(&screen, over: 0, at: speed)
        for step in 0...400 {
            #expect(screen.tellsOfWeekUnderCursor(at: start + Double(step) * frame))
        }
    }

    @Test(arguments: [-9_000.0, -900, 900, 9_000])
    func `[SR-47608d630086/AK-yrnz] each throw goes on by one year, however fast it is`(
        speed: Double
    ) {
        var screen = screen(open: .hours(.year))
        let year = screen.place.period(.year)
        hurl(&screen, over: speed / 60, at: speed)
        #expect(screen.place.period(.year) == year.advanced(by: speed < 0 ? -1 : 1))
        for step in 0...400 {
            #expect(screen.tellsOfWhatIsSeen(at: start + Double(step) * frame))
        }
    }

    @Test(arguments: [-70.0, 70])
    func `[SR-47608d630086/AK-qpvb] a short way without speed leads back to the year`(
        way: Double
    ) {
        var screen = screen(open: .hours(.year))
        let place = screen.place
        hurl(&screen, over: way, at: 0)
        #expect(screen.place == place && screen.rests(soonAfter: start))
    }

    @Test
    func `a hand stops a throw where it is seen`() {
        var screen = screen()
        hurl(&screen, over: 90, at: 1_800)
        let touch = start + 0.15
        let seen = screen.pose(at: touch)
        screen.scroll(.touched(0), at: touch)
        for moment in [touch, touch + 3] {
            #expect(abs(screen.pose(at: moment).week - seen.week) < 1e-6)
        }
        #expect(screen.tappedWeek(at: 220, touch) == nil, "A click only stops it")
    }

    @Test
    func `a hand stops a year on its way`() {
        var screen = screen(open: .hours(.year))
        hurl(&screen, over: 90, at: 1_800)
        let touch = start + 0.15
        let seen = screen.pose(at: touch)
        screen.scroll(.touched(0), at: touch)
        #expect(!seen.yearPlace.isWhole)
        #expect(abs(screen.pose(at: touch + 3).firstWeek - seen.firstWeek) < 1e-6)
    }

    @Test
    func `a step takes the strip out of a throw`() {
        var screen = screen()
        let week = screen.pose(at: start).week
        hurl(&screen, over: 90, at: 1_800)
        screen.take(.today, at: start + 0.1)
        #expect(screen.pose(at: start + 5).week == week)
    }

    @Test
    func `for less motion the strip still glides after a hand, and all else is there at once`() {
        var screen = screen(open: .hours(.year))
        screen.reducesMotion = true
        hurl(&screen, over: 200, at: 1_500)
        let pose = screen.pose(at: start + 0.05)
        #expect(pose.firstWeek != pose.firstWeek.rounded())
        #expect(pose.week == Double(Weeks.number(of: screen.place.day)))
        #expect(screen.rests(soonAfter: start))
    }

    @Test
    func `for less motion the weeks still glide after a hand, and the month is there at once`() {
        var screen = screen()
        screen.reducesMotion = true
        hurl(&screen, over: 0, at: 2_800)
        let goal = Pose(at: screen.place)
        let pose = screen.pose(at: start + 0.05)
        #expect(pose.week < goal.week - 5 && pose.month == goal.month)
        #expect(screen.pose(at: start + 5) == goal)
    }

    @Test
    func `among the weeks that a setting changes, the look begins where a throw ends`() throws {
        var journeys = try Journeys()
        journeys.change()
        let hand = start + 1.2
        journeys.screen.scroll(.touched(0), at: hand)
        journeys.screen.scroll(.lifted, at: hand)
        let goal = journeys.screen.motion.pose(at: hand).week.rounded() + 7
        journeys.screen.scroll(.thrown(speed: 7 * 56 / 0.34), at: hand)
        journeys.screen.scroll(.rested, at: hand)
        let screen = journeys.screen
        // Without a throw the strip would be on its way home by now.
        let late = hand + 1.2
        #expect(abs(screen.pose(at: late).week - goal) < 0.2)
        #expect(screen.tellsOfWeekUnderCursor(at: late) && screen.place.day == screen.today)
        #expect(screen.pose(at: hand + 6) == Pose(at: screen.place, hours: 45))
    }

    @Test
    func `a hand that has lost the strip to a step throws nothing`() {
        var screen = screen()
        screen.scroll(.touched(0), at: start)
        screen.take(.move(2), at: start)
        let before = screen
        screen.scroll(.thrown(speed: 4_000), at: start)
        #expect(screen == before)
    }
}
