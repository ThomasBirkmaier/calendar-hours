import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// How the screen follows the beginning and the end of the use of days on site.
struct DaysOnSiteScreenTests {
    /// What is known without a commute title.
    private var unused: Facts {
        var scenario = Scenario()
        scenario.select("Commute", in: .commute, isSelected: false)
        return scenario.unread
    }

    /// What is known with a commute title.
    private var used: Facts { Scenario().unread }

    @Test
    func `the hours have all the room from the first frame on`() {
        #expect(Screen(unused, room: Screen.on().room).pose(at: start).onSite == 0)
        #expect(Screen(used, room: Screen.on().room).pose(at: start).onSite == 1)
    }

    @Test
    func `the hours take the room evenly and give it back`() {
        var screen = Screen.on()
        screen.follow(unused, at: start)
        #expect(!screen.place.countsDaysOnSite && screen.pose(at: start).onSite == 1)
        let end = screen.restsFrom(at: start)
        let way = stride(from: 0, through: end.timeIntervalSince(start), by: frame)
            .map { screen.pose(at: start + $0).onSite }
        #expect(zip(way, way.dropFirst()).allSatisfy { $0 >= $1 && $0 - $1 < 0.1 })
        #expect(screen.pose(at: end).onSite == 0 && screen.rests(soonAfter: start))
        screen.follow(used, at: end)
        #expect(screen.place.countsDaysOnSite && screen.pose(at: end).onSite == 0)
        #expect(screen.pose(at: screen.restsFrom(at: end)).onSite == 1)
    }

    @Test
    func `with less motion the hours have the room at once`() {
        var screen = Screen.on()
        screen.reducesMotion = true
        screen.follow(unused, at: start)
        #expect(screen.pose(at: start).onSite == 0)
    }

    @Test(arguments: [Place.Open.attendance(.week), .attendance(.month), .attendance(.year)])
    func `the strip stays where it is while the days on site go`(open: Place.Open) {
        var screen = Screen.on()
        screen.take(.tap(open), at: start)
        let rest = screen.restsFrom(at: start)
        let before = screen.pose(at: rest)
        screen.follow(unused, at: rest)
        for seconds in stride(from: 0, through: 1, by: 0.05) {
            let pose = screen.pose(at: rest + seconds)
            #expect(pose.week == before.week && pose.zoom == before.zoom && pose.opening == 0)
        }
        #expect(screen.pose(at: screen.restsFrom(at: rest)).share == 0)
    }

    @Test
    func `days on site stay open without a calendar, and their frame goes and comes`() {
        var (scenario, screen) = (Scenario(), Screen.on())
        screen.take(.tap(.attendance(.month)), at: start)
        let known = scenario.facts
        scenario.removeCalendar(Scenario.vacation)
        screen.follow(scenario.facts, at: start + 5)
        #expect(screen.place.open == .attendance(.month))
        #expect(screen.pose(at: start + 5).daysKnown == 1)
        #expect(screen.pose(at: screen.restsFrom(at: start + 5)).daysKnown == 0)
        screen.comeBack(on: Day(15, 10, 2_026), at: start + 9)
        #expect(screen.pose(at: start + 9).daysKnown == 0)
        screen.follow(known, at: start + 9)
        #expect(screen.pose(at: screen.restsFrom(at: start + 9)).daysKnown == 1)
    }

    @Test(arguments: [0, 0.1])
    func `the days leave an open grid until they are out of it or come back`(after: Double) {
        for (wait, isOpen) in [(0.05, false), (2, true)] {
            var screen = Screen.on()
            screen.take(.tap(.attendance(.month)), at: start)
            #expect(!screen.pose(at: start + wait).leavesOpenGrid)
            screen.follow(unused, at: start + wait)
            let back = start + wait + after
            #expect(screen.pose(at: back).leavesOpenGrid == isOpen)
            #expect(!screen.pose(at: start + 9).leavesOpenGrid)
            screen.follow(used, at: back)
            #expect(!screen.pose(at: back).leavesOpenGrid)
        }
    }

    @Test
    func `news that say the same change nothing`() {
        var screen = Screen.on()
        screen.take(.tap(.attendance(.month)), at: start)
        let before = screen
        screen.follow(used, at: start + 0.1)
        #expect(screen == before)
    }

    @Test
    func `another day keeps what is known about days on site`() {
        var screen = Screen(unused, room: Screen.on().room)
        let later = Day(15, 10, 2_026)
        screen.comeBack(on: later, at: start)
        #expect(screen.place == Place(today: later, countsDaysOnSite: false))
        #expect(screen.pose(at: start).onSite == 0)
        screen.take(.tap(.attendance(.month)), at: start)
        #expect(screen.place.open == .hours(.month))
    }
}
