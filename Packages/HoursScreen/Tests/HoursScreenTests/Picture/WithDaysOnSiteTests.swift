import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The whole picture for somebody who uses days on site, in a few numbers for each state.
///
/// What somebody without them sees is made of the same marks, so a change for the one can easily
/// move something for the other. Such a mark changes a sum, however small its way is.
struct WithDaysOnSiteTests {
    /// What is open, and the number of the marks that are seen with the sum of their places.
    private static let states: [(open: Place.Open?, sums: [Double])] = [
        (nil, [172, 263_006.03]),
        (.hours(.week), [205, 292_928.93]),
        (.hours(.month), [217, 230_141.50]),
        (.hours(.year), [125, 184_470.58]),
        (.attendance(.week), [192, 291_030.02]),
        (.attendance(.month), [243, 266_585.22]),
        (.attendance(.year), [326, 485_704.06]),
        (.others(.week), [172, 260_396.89]),
        (.others(.year), [125, 179_990.81]),
        (.settings(nil), [111, 185_631.44]),
    ]

    private var scenario = Scenario()

    init() throws {
        try scenario.setTarget(36)
        scenario.setGoal(60)
        scenario.addOrdinaryDays(Day(31, 8, 2_026)...Day(15, 10, 2_026))
        for day in [Day(23, 9, 2_026), Day(16, 10, 2_026)] {
            scenario.addAllDay("Hiking", on: day...day)
        }
        scenario.addOther("Training", 18..<20, on: scenario.today)
    }

    /// Returns all marks above and in the strip once everything rests.
    private func marks(_ open: Place.Open?) -> [Mark] {
        let room = Room(size: Size(width: 402, height: 778))
        var screen = Screen(scenario.facts, room: room)
        let strip = scenario.picture
        screen.fit(strip, at: start - 60)
        if let open { screen.take(.tap(open), at: start) }
        let rest = max(screen.restsFrom(at: start), start)
        let (pose, scale) = (screen.pose(at: rest), screen.scale(at: rest))
        let runner = strip.runner(on: scale)
        let week = WeekPicture(above: strip)
            .drawing(pose, in: room, scenario.week().note, width: Ruler.width(of:_:))
        let months = runner.months.flatMap { [$0.name, $0.figure].compactMap(\.self) }
        let marks = strip.marks(on: scale) + runner.marks + runner.labels + months + runner.cursor
        return (marks + week.marks + room.frames(pose)).filter(\.isSeen)
    }

    /// Returns the places of a mark with its opacity as one number.
    private func measure(_ mark: Mark) -> Double {
        let box = mark.frame ?? mark.fade ?? mark.bounds
        return (box.left + box.right + box.top + box.bottom) * mark.opacity
    }

    @Test(arguments: states)
    func `nothing has moved for somebody who uses days on site`(open: Place.Open?, sums: [Double]) {
        let marks = marks(open)
        let total = marks.reduce(0) { $0 + measure($1) }
        #expect(Double(marks.count) == sums[0] && abs(total - sums[1]) < 0.01)
    }
}
