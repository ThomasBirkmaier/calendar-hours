import HoursCore
import Testing

@testable import HoursScreen

struct WeekdayLabelsTests {
    private func letters(_ pose: Pose, width: Double = 440) -> [Mark] {
        WeekdayLabels(scale: StripScale(pose, width: width)).marks
    }

    /// Returns the middles of all letters, which stand below each other.
    private func middles(_ marks: [Mark]) -> Set<Double> {
        Set(marks.compactMap(\.label?.room.middle))
    }

    @Test
    func `the letters of the weekdays stand at the edge on the middles of their rows`() {
        let marks = letters(.resting(.attendance(.month)))
        #expect(marks.map(\.label?.texts.first) == ["M", "T", "W", "T", "F"])
        let rows = Weekday.allCases.prefix(5).map(StripScale(.resting()).level)
        #expect(zip(marks, rows).allSatisfy { abs(($0.label?.room.level ?? 0) - $1) < 1e-9 })
        #expect(middles(marks) == [11] && marks.allSatisfy { $0.tone == .soft })
    }

    @Test
    func `they come into the grid and go when a calendar takes the strip`() {
        let days = Pose.resting(.attendance(.week))
        #expect(letters(.resting()).isEmpty && letters(days.with(.calendar, 1)).isEmpty)
        #expect(letters(days.with(.share, 0.75)).allSatisfy { $0.opacity == 0.5 })
        #expect(letters(days.with(.calendar, 0.25)).allSatisfy { $0.opacity == 0.75 })
    }

    @Test(arguments: [320.0, 375, 440, 1_024, 1_280, 2_560])
    func `they stand beside the first week of a year, however wide the window is`(width: Double) {
        let year = Pose.resting(.attendance(.year))
        let scale = StripScale(year, width: width)
        let first = scale.middle(of: Int(year.firstWeek)) - scale.width / 2
        let middle = middles(letters(year, width: width)).first ?? 0
        #expect(abs(middle - max(first - 16, 9)) < 1e-9)
        // A letter takes up to 11 points.
        #expect(middle >= 5.5 && middle + 5.5 < first)
    }

    @Test
    func `on the way to a year they go along evenly`() {
        let month = Pose.resting(.attendance(.month))
        let ways = (0...400)
            .map { middles(letters(month.with(.zoom, 1 + Double($0) / 100), width: 1_280)) }
        #expect(ways.allSatisfy { $0.count == 1 } && ways.first == [11])
        let places = ways.compactMap(\.first)
        #expect(zip(places, places.dropFirst()).allSatisfy { abs($0 - $1) < 5 })
    }
}
