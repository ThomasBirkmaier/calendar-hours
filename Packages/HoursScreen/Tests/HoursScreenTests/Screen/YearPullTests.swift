import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// A hand that pulls the strip from one year to another.
struct YearPullTests {
    /// Returns the screen of a year.
    private func year(_ today: Day = Day(14, 10, 2_026)) -> Screen {
        var screen = Screen.on(today)
        screen.take(.tap(.hours(.year)), at: start - 9)
        return screen
    }

    /// Returns the year with a number.
    private func period(_ year: Int) -> Period { Period(.year, containing: Day(1, 7, year)) }

    @Test(arguments: [-9_000.0, -900, -200, 200, 900, 9_000])
    func `[SR-47608d630086/AK-yrnz] each push goes on by one year, however fast it is`(
        speed: Double
    ) {
        var screen = year()
        var view = FakeScrollView()
        let step = speed < 0 ? -1 : 1
        for count in 1...3 {
            _ = view.flick(&screen, by: speed / 60, speed: speed)
            #expect(screen.place.period(.year) == period(2_026 + count * step))
            #expect(screen.rests(soonAfter: view.moment))
        }
    }

    @Test
    func `a finger beside the glass pulls the years too, and one on it moves the glass`() {
        let screen = year()
        let glass = screen.middleOfGlass(at: start)
        // The glass over a year is narrower than a finger, so it takes hold a little beside it.
        let places = [0.0, 21, -21, 23, -23, -200]
        let years = places.map { place in
            var (held, view) = (screen, FakeScrollView())
            view.finger = Spot(left: glass.left + place, top: glass.top)
            _ = view.flick(&held, by: 40, speed: 900)
            return held.place.period(.year)
        }
        let (this, next) = (period(2_026), period(2_027))
        #expect(years == [this, this, this, next, next, next])
    }

    @Test
    func `the strip stays under the finger while it pulls the years`() {
        var screen = year()
        let week = Weeks.number(of: Day(13, 8, 2_026))
        screen.scroll(.touched(0), at: start)
        let place = screen.scale(at: start).middle(of: week)
        for way in stride(from: 0.0, through: 300, by: 20) {
            screen.scroll(.moved(way), at: start)
            #expect(abs(screen.scale(at: start).middle(of: week) - (place - way)) < 1e-6)
        }
    }

    @Test(arguments: [-1.0, 1])
    func `the figures turn to the year that is nearer, and back with the hand`(side: Double) {
        var screen = year()
        let day = screen.place.day
        screen.scroll(.touched(0), at: start)
        for (way, years) in [(180.0, 0), (210, 1), (560, 1), (610, 2), (210, 1), (150, 0)] {
            screen.scroll(.moved(way * side), at: start)
            let goal = period(2_026 + years * Int(side))
            #expect(screen.period(.year, at: start) == goal)
            #expect(screen.place.period(.year) == goal)
        }
        // The week that was read is read again.
        #expect(screen.place.day == day)
        screen.scroll(.moved(0), at: start + 1)
        screen.scroll(.lifted, at: start + 1)
        screen.scroll(.rested, at: start + 1)
        #expect(screen.place.day == day && screen.rests(soonAfter: start + 1))
    }

    @Test
    func `the year of today is read in the week of today, and any other in its first week`() {
        var screen = year()
        screen.take(.visit(week: Weeks.number(of: Day(14, 1, 2_025))), at: start - 9)
        #expect(screen.place.period(.year) == period(2_025))
        var view = FakeScrollView()
        _ = view.flick(&screen, by: 30, speed: 900)
        #expect(screen.place.day == screen.today)
        _ = view.flick(&screen, by: 30, speed: 900)
        #expect(screen.place.day == Weeks.entry(to: period(2_027), today: screen.today))
    }

    @Test(arguments: [-70.0, -30, 30, 70])
    func `[SR-47608d630086/AK-qpvb] a short way leads back to the year`(way: Double) {
        var screen = year()
        let place = screen.place
        var view = FakeScrollView()
        _ = view.flick(&screen, by: way, speed: 0)
        #expect(screen.place == place && screen.rests(soonAfter: view.moment))
    }

    @Test
    func `[SR-47608d630086/AK-bxkv] a hand that goes far leads on by as many years as it has gone`()
    {
        var screen = year()
        var view = FakeScrollView()
        _ = view.flick(&screen, by: 800, speed: 0)
        #expect(screen.place.period(.year) == period(2_028))
        #expect(screen.rests(soonAfter: view.moment))
    }

    @Test
    func `a hand that stops a year on its way takes it over where it is seen`() {
        var screen = year()
        screen.take(.move(1), at: start)
        let touch = start + 0.1
        let seen = screen.pose(at: touch).yearPlace
        screen.scroll(.touched(0), at: touch)
        #expect(!seen.isWhole && screen.pose(at: touch).yearPlace == seen)
        #expect(screen.pose(at: touch + 2).yearPlace == seen)
        // It is let go without having moved, so the system tells of a short way at the most.
        let landing = screen.landing(near: 0, at: touch)
        screen.scroll(.moved(landing), at: touch)
        screen.scroll(.rested, at: touch)
        #expect(screen.pose(at: touch).yearPlace.isWhole && screen.rests(soonAfter: touch))
    }
}
