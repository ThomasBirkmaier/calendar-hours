import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// How the strip makes room for the list of all calendars without a role.
struct ListTests {
    private var scenario = Scenario()

    /// Creates five calendars with events in 2026, one of which has some in 2025 as well.
    init() {
        for name in ["Training", "Study", "Errands", "Family", "Reading"] {
            scenario.calendars.append(name)
            scenario.add(name, on: scenario.today, at(9)..<at(10), in: name)
        }
        scenario.add("Course", on: Day(14, 10, 2_025), at(9)..<at(12), in: "Study")
    }

    private func screen() -> Screen {
        var screen = Screen.on(scenario.today)
        screen.fit(scenario.picture, at: .distantPast)
        return screen
    }

    @Test
    func `the list has a line for two calendars each and keeps them until it has gone`() {
        var screen = screen()
        #expect(screen.pose(at: start).lines == 1)
        screen.take(.tap(.others(.week)), at: start)
        let way = screen.pose(at: start + 0.1)
        #expect(0 < way.list && way.list < 1 && way.lines == 3)
        #expect(screen.pose(at: start + 2).list == 1)
        #expect(screen.room.calendarCells(screen.pose(at: start + 2)).count == 6)
        screen.take(.tap(.others(.week)), at: start + 2)
        #expect(screen.pose(at: start + 2.1).lines == 3)
        #expect(screen.pose(at: start + 4).list == 0)
    }

    @Test
    func `the events of a calendar take the place of the list and come back from the settings`() {
        var screen = screen()
        screen.take(.tap(.others(.month)), at: start - 9)
        let study = Step.tap(.other(CalendarID("Study"), .month))
        for (step, time) in [(study, start), (.back, start + 2), (study, start + 4)] {
            screen.take(step, at: time)
            let poses = (0...120).map { screen.pose(at: time + Double($0) * frame) }
            #expect(poses.allSatisfy { abs($0.list + $0.events - 1) < 1e-9 && $0.lines == 3 })
            #expect(poses.last?.events == (step == .back ? 0 : 1))
        }
        screen.take(.tap(.settings(nil)), at: start + 6)
        #expect(screen.pose(at: start + 8).events == 0)
        screen.take(.back, at: start + 8)
        #expect(screen.pose(at: start + 10).events == 1 && screen.pose(at: start + 10).list == 0)
        screen.take(.back, at: start + 10)
        #expect(screen.pose(at: start + 12).list == 1)
    }

    @Test
    func `the rows stay narrow when a calendar is asked for while the list still opens`() {
        var screen = screen()
        screen.take(.tap(.others(.week)), at: start)
        screen.take(.tap(.other(CalendarID("Study"), .week)), at: start + 0.2)
        let rows = (0...120)
            .map { number in
                let pose = screen.pose(at: start + 0.2 + Double(number) * frame)
                return screen.room.heights(pose).month.height
            }
        // One of the two comes to rest a frame before the other one.
        #expect(zip(rows, rows.dropFirst()).allSatisfy { $0 > $1 - 0.05 })
    }

    @Test
    func `the strip takes its room back only once the rows of the list have gone`() {
        var screen = screen()
        screen.take(.tap(.others(.week)), at: start - 9)
        screen.take(.back, at: start)
        #expect(screen.pose(at: start + 0.2).list == 1)
        #expect(screen.pose(at: start + 0.3).list < 0.9)
        #expect(screen.restsFrom(at: start) > start + 0.216 + 0.48)
        // A finger on the strip does not make it wait again.
        screen.scroll(.touched(0), at: start + 0.2)
        #expect(screen.pose(at: start + 0.3).list < 0.9)
        #expect(screen.pose(at: start + 2).list == 0)
    }

    @Test
    func `a list that is opened again while its rows go stays, and one without rows goes at once`()
    {
        var screen = screen()
        screen.take(.tap(.others(.week)), at: start - 9)
        screen.take(.back, at: start)
        screen.take(.tap(.others(.week)), at: start + 0.1)
        #expect((0...90).allSatisfy { screen.pose(at: start + Double($0) * frame).list == 1 })
        screen.take(.back, at: start + 3)
        screen.take(.tap(.others(.week)), at: start + 6)
        // Nothing has come yet that the strip would have to wait for.
        screen.take(.back, at: start + 6.1)
        let going = (0...120).map { screen.pose(at: start + 6.1 + Double($0) * frame).list }
        #expect(going[0] < 0.3 && going.allSatisfy { $0 < 0.35 } && going[120] < 0.001)
    }

    @Test
    func `the strip goes evenly to the lines of another year`() {
        var screen = screen()
        screen.take(.tap(.others(.month)), at: start - 9)
        screen.take(.day(Day(14, 10, 2_025)), at: start)
        let lines = stride(from: 0, through: 2, by: frame)
            .map { screen.pose(at: start + $0).lines }
        #expect(lines.first == 3 && lines.last == 1)
        #expect(zip(lines, lines.dropFirst()).allSatisfy { $0 >= $1 && $0 - $1 < 0.1 })
        // A year without any keeps the place of one line.
        screen.take(.day(Day(14, 10, 2_024)), at: start + 3)
        #expect(screen.pose(at: start + 6).lines == 1)
    }

    @Test
    mutating func `another reading with more calendars moves the strip evenly`() {
        var screen = screen()
        screen.take(.tap(.others(.week)), at: start - 9)
        for name in ["Garden", "Music"] {
            scenario.calendars.append(name)
            scenario.add(name, on: scenario.today, at(9)..<at(10), in: name)
        }
        screen.fit(scenario.picture, at: start)
        let lines = [0, 0.1, 2].map { screen.pose(at: start + $0).lines }
        #expect(lines[0] == 3 && 3 < lines[1] && lines[1] < 4 && lines[2] == 4)
    }

    @Test
    func `the list keeps its page until it is opened anew`() {
        var screen = screen()
        let (list, study) = (
            Step.tap(.others(.week)), Step.tap(.other(CalendarID("Study"), .week)),
        )
        screen.take(list, at: start - 9)
        screen.turnList()
        screen.turnList()
        for step in [study, .tap(.settings(nil)), .back, .move(1), .back, .back] {
            screen.take(step, at: start)
            #expect(screen.listPage == 2)
        }
        // It has closed with its page. Only the next list begins with its first one.
        #expect(!screen.place.hasList)
        screen.take(study, at: start + 2)
        #expect(screen.listPage == 2 && !screen.place.hasList)
        screen.take(list, at: start + 4)
        #expect(screen.listPage == 0 && screen.place.hasList)
        // Pages that were turned are never taken back, so the list is still the same one.
        #expect(screen.turnedPages == 2)
    }

    @Test
    func `with less motion the list is there at once`() {
        var screen = screen()
        screen.reducesMotion = true
        screen.take(.tap(.others(.week)), at: start)
        #expect(screen.pose(at: start).list == 1 && screen.pose(at: start).lines == 3)
    }
}
