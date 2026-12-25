import HoursCore
import Testing

@testable import HoursScreen

/// The picture while the strip goes from one week to the next one.
struct WeekToWeekTests {
    private var scenario = Scenario()
    private let monday = Day(12, 10, 2_026)
    private var next: Day { monday.advanced(by: 7) }

    /// Returns what is seen after a part of the way from this week to the next one.
    private func drawing(at part: Double, opening: Double = 0) -> WeekDrawing {
        let start = Pose.resting(on: monday).with(.opening, opening)
        return scenario.weekPicture(monday, next)
            .drawing(
                start.with(.week, start.week + part),
                in: .usual,
                nil,
                width: Ruler.width(of:_:),
            )
    }

    private func width(at part: Double) -> Double { drawing(at: part).blocks.first?.width ?? 0 }

    @Test(arguments: [0, 0.5, 1])
    mutating func `at rest on a week it is this week alone`(opening: Double) {
        scenario.addOrdinaryDays(monday...monday.advanced(by: 4))
        let alone = scenario.drawing(opening: opening)
        scenario.addAllDay("Hiking", on: next...next.advanced(by: 5))
        scenario.add("Night", on: next.advanced(by: 5), at(0)..<at(24))
        let start = Pose.resting(on: scenario.today).with(.opening, opening)
        let drawing = scenario.weekPicture(scenario.today, next)
            .drawing(start, in: .usual, scenario.week().note, width: Ruler.width(of:_:))
        #expect(drawing == alone)
    }

    @Test
    mutating func `a day goes evenly from its hours to those of the next week`() {
        scenario.add("Focus", on: monday, at(8)..<at(12))
        scenario.add("Focus", on: next, at(8)..<at(16))
        let widths = stride(from: 0.0, through: 1, by: 0.125).map(width)
        #expect(widths == widths.sorted())
        #expect(abs(widths[4] - (widths[0] + widths[8]) / 2) < 0.67)
    }

    @Test
    mutating func `what only one week has grows out of nothing and shrinks to nothing`() {
        scenario.add("Focus", on: monday, at(8)..<at(16))
        #expect(width(at: 0.95) < 2 && width(at: 0.5) > 20 && width(at: 0.5) < 40)
        scenario.add("Focus", on: next.advanced(by: 1), at(8)..<at(16))
        #expect(drawing(at: 0.01).blocks.last.map(\.width).map { $0 < 1 } == true)
        #expect(drawing(at: 0.5).blocks.count == 2)
    }

    @Test
    mutating func `a day that comes is pale as long as it is a sliver`() {
        scenario.add("Focus", on: next, at(8)..<at(16))
        let opacities = [0.1, 0.25, 0.4, 0.6]
            .map { part in
                drawing(at: part).marks.first { $0.tone == .home }?.opacity ?? 0
            }
        #expect(opacities == opacities.sorted() && opacities[0] < 0.1 && opacities[3] == 1)
    }

    @Test
    mutating func `the dots stay behind the hours and the target all the way`() throws {
        try scenario.setTarget(36)
        for day in 0..<3 { scenario.add("Focus", on: monday.advanced(by: day), at(8)..<at(17)) }
        scenario.addAllDay("Hiking", on: monday.advanced(by: 3)...monday.advanced(by: 4))
        scenario.addOrdinaryDays(next...next.advanced(by: 4))
        for step in 0...40 {
            let drawing = drawing(at: Double(step) / 40)
            let end = drawing.blocks.last?.right ?? 0
            let notch = drawing.marks.first { $0.tone == .ink && !$0.line.isEmpty }?.line[0].left
            for dot in drawing.marks.compactMap(\.dot?.left) {
                #expect(dot - 3.5 > end && dot - 3.5 > notch ?? 0)
            }
        }
    }

    @Test
    mutating func `a target that only one week has comes from the start of the line`() throws {
        try scenario.setTarget(36)
        scenario.addAllDay("Hiking", on: monday...monday.advanced(by: 4))
        let notches = [0, 0.25, 0.5, 1]
            .map { part in drawing(at: part).marks.first { $0.tone == .ink && !$0.line.isEmpty } }
        let hour = (440 - 20 - 86 - 28 - 20) / 42.4
        #expect(notches[0] == nil && (notches[1]?.opacity ?? 1) < 0.5)
        #expect(abs((notches[2]?.line[0].left ?? 0) - 20 - 18 * hour) < 0.34)
        #expect(notches[2]?.opacity == 1 && notches[3]?.opacity == 1)
    }

    @Test
    mutating func `in the opened week events that share time go to each other's times`() {
        scenario.add("Focus", on: monday, at(8)..<at(12))
        scenario.add("Focus", on: next, at(10)..<at(16))
        let blocks = [0, 0.5, 1].map { drawing(at: $0, opening: 1).blocks }
        #expect(blocks.allSatisfy { $0.count == 1 })
        let lefts = blocks.compactMap(\.first?.left)
        #expect(abs(lefts[1] - (lefts[0] + lefts[2]) / 2) < 0.67)
        // Its name is the same in both weeks and stays.
        #expect(
            drawing(at: 0.5, opening: 1).labels.first { $0.text == "Focus" }?.mark.opacity == 1
        )
    }

    @Test
    mutating func `other events stay where they are and fade one after the other`() {
        scenario.add("Focus", on: monday, at(8)..<at(12))
        scenario.add("Review", on: next, at(13)..<at(17))
        let parts = [0.2, 0.5, 0.8].map { drawing(at: $0, opening: 1) }
        #expect(parts[1].blocks.isEmpty)
        #expect(parts[0].blocks.map(\.width) == drawing(at: 0, opening: 1).blocks.map(\.width))
        #expect(!parts[0].labels.contains { $0.text == "Review" })
        #expect(!parts[2].labels.contains { $0.text == "Focus" })
    }

    @Test
    mutating func `an event that goes makes room for one that gets longer`() {
        scenario.add("Focus", on: monday, at(9)..<at(11))
        scenario.add("Review", on: monday, at(11, 30)..<at(14))
        scenario.add("Focus", on: next, at(9)..<at(18))
        var opacities: [Double] = []
        for step in 0...40 {
            let drawing = drawing(at: Double(step) / 40, opening: 1)
            let blocks = drawing.blocks
            #expect(zip(blocks, blocks.dropFirst()).allSatisfy { $1.left - $0.right > -0.34 })
            let review = drawing.marks.last { $0.tone == .home && $0.space == blocks.last }
            if blocks.count == 2 { opacities.append(review?.opacity ?? 1) }
        }
        #expect(opacities.first == 1 && opacities == opacities.sorted(by: >))
        #expect((opacities.last ?? 1) < 0.3)
    }

    @Test
    mutating func `the texts of the rows change in the middle`() {
        scenario.add("Project", on: monday.advanced(by: 5), at(8)..<at(16))
        let days = [0.45, 0.55].map { drawing(at: $0, opening: 1).rows.map(\.id) }
        #expect(days.map(\.first) == [monday, next])
        // A Saturday that is about to go says nothing any more.
        #expect(days.map(\.count) == [6, 5])
        #expect(drawing(at: 0.45, opening: 1).rows.last?.hours.opacity == 0)
        #expect(drawing(at: 0.45, opening: 1).rows.first?.hours.opacity == 1)
    }

    @Test
    mutating func `a week that has not been read shows nothing, and the next one comes beside it`()
    {
        scenario.addOrdinaryDays(next...next.advanced(by: 4))
        let picture = scenario.weekPicture(next)
        let start = Pose.resting(.hours(.week), on: monday)
        let drawings = [0, 0.4, 0.75, 1]
            .map { part in
                picture.drawing(
                    start.with(.week, start.week + part),
                    in: .usual,
                    nil,
                    width: Ruler.width(of:_:),
                )
            }
        #expect(drawings[0].marks.isEmpty && drawings[1].marks.isEmpty)
        #expect(drawings[2].blocks.count == 10 && drawings[3].blocks.count == 10)
        #expect(drawings.map(\.rows.count) == [0, 0, 5, 5])
        #expect((drawings[2].rows.first?.hours.opacity ?? 1) < 1)
    }
}
