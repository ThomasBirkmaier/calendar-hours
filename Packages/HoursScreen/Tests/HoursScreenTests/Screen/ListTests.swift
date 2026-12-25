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
    func `with less motion the list is there at once`() {
        var screen = screen()
        screen.reducesMotion = true
        screen.take(.tap(.others(.week)), at: start)
        #expect(screen.pose(at: start).list == 1 && screen.pose(at: start).lines == 3)
    }
}
