import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The whole picture on a phone, in a few numbers for each state.
///
/// What somebody without days on site sees is made of the same marks as what somebody with them
/// does, and so is a wide window. So a change for the one can easily move something for the other.
/// Such a mark changes a sum, however small its way is.
struct PhoneTests {
    /// What is open, and the number of the marks that are seen with the sum of their places.
    private typealias State = (open: Place.Open?, sums: [Double])

    private static let withDaysOnSite: [State] = [
        (nil, [168, 259_958.14]),
        (.hours(.week), [201, 289_218.06]),
        (.hours(.month), [211, 225_030.25]),
        (.hours(.year), [179, 277_400.81]),
        (.attendance(.week), [192, 291_030.02]),
        (.attendance(.month), [243, 266_585.22]),
        (.attendance(.year), [327, 486_788.06]),
        (.others(.week), [168, 257_949.83]),
        (.others(.year), [179, 272_740.84]),
        (.settings(nil), [165, 278_977.19]),
    ]
    private static let withoutDaysOnSite: [State] = [
        (nil, [167, 291_164.95]),
        (.hours(.week), [199, 316_889.13]),
        (.hours(.month), [210, 280_641.22]),
        (.hours(.year), [169, 292_278.31]),
        (.others(.week), [167, 287_408.34]),
        (.others(.month), [210, 275_657.27]),
        (.others(.year), [169, 284_332.36]),
        (.other(CalendarID("Training"), .week), [113, 203_382.47]),
        (.other(CalendarID("Training"), .month), [142, 172_328.82]),
        (.settings(nil), [156, 292_002.22]),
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
    private func marks(_ open: Place.Open?, in room: Room) -> [Mark] {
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

    /// Returns how many marks are seen with something open, and the sum of their places.
    private func sums(_ open: Place.Open?, on size: Size) -> [Double] {
        let marks = marks(open, in: Room(size: size))
        return [Double(marks.count), marks.reduce(0) { $0 + measure($1) }]
    }

    @Test(arguments: withDaysOnSite)
    func `nothing has moved on a phone`(open: Place.Open?, sums: [Double]) {
        let now = self.sums(open, on: Size(width: 402, height: 778))
        #expect(now[0] == sums[0] && abs(now[1] - sums[1]) < 0.01, "\(now)")
    }

    @Test(arguments: withoutDaysOnSite)
    func `nothing has moved on a phone without days on site`(
        open: Place.Open?,
        sums: [Double],
    ) {
        var test = self
        test.scenario.select("Commute", in: .commute, isSelected: false)
        let now = test.sums(open, on: Size(width: 440, height: 860))
        #expect(now[0] == sums[0] && abs(now[1] - sums[1]) < 0.01, "\(now)")
    }
}
