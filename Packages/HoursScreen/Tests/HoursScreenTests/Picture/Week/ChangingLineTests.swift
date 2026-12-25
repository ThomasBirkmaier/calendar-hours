import HoursCore
import Testing

@testable import HoursScreen

/// The line of the week while it goes from what was known of it to what is known now.
struct ChangingLineTests {
    private static let monday = Day(12, 10, 2_026)
    private static let week = Weeks.number(of: monday)
    private static let room = Room(size: Size(width: 440, height: 860), density: 60)

    private var scenario = Scenario()

    init() throws {
        try scenario.setTarget(36)
        scenario.addOrdinaryDays(Self.monday...Self.monday.advanced(by: 2))
    }

    /// Returns the picture that comes out of this week once a day at home and four more hours are
    /// known, and other targets.
    private func change() throws -> StripPicture {
        var next = scenario
        next.add("Review", on: Self.monday, at(17)..<at(21))
        next.add("Focus", on: Self.monday.advanced(by: 3), at(8)..<at(16))
        try next.setTarget(30)
        return next.picture.replacing(scenario.picture, on: StripScale(.resting(on: Self.monday)))
    }

    private func drawing(_ picture: StripPicture, _ pose: Pose) -> WeekDrawing {
        WeekPicture(above: picture)
            .drawing(pose, in: Self.room, nil, width: Ruler.width(of:_:))
    }

    @Test
    func `the days and the target go evenly to their new places, as the columns of the strip do`()
        throws
    {
        let (picture, pose) = (try change(), Pose.resting(on: Self.monday))
        let widths = [0, 0.5, 1]
            .map { drawing(picture, pose.with(.renewal, $0)).blocks.map(\.width) }
        #expect(widths[0].count == 3 && widths[2].count == 4)
        #expect(abs(widths[1][0] - (widths[0][0] + widths[2][0]) / 2) < 0.1)
        let jump = Seen.jump(from: 0, to: 1) { drawing(picture, pose.with(.renewal, $0)) }
        #expect(jump == nil)
    }

    @Test
    func `a day that loses its work shrinks to nothing, also while the week opens`() {
        var last = scenario
        last.add("Focus", on: Self.monday.advanced(by: 3), at(8)..<at(16))
        let scale = StripScale(.resting(on: Self.monday))
        let picture = scenario.picture.replacing(last.picture, on: scale)
        let pose = Pose.resting(on: Self.monday)
        let counts = [0, 0.5, 0.95, 1]
            .map { drawing(picture, pose.with(.renewal, $0)).blocks.count }
        #expect(counts == [4, 4, 4, 3])
        #expect(
            drawing(picture, pose.with(.renewal, 0)).blocks == drawing(last.picture, pose).blocks
        )
        for start in [pose, pose.with(.week, pose.week + 0.02)] {
            let jump = Seen.jump(from: 0, to: 1) { drawing(picture, start.with(.renewal, $0)) }
            #expect(jump == nil)
        }
        let half = pose.with(.renewal, 0.5)
        let opening = Seen.jump(from: 0, to: 1) { drawing(picture, half.with(.opening, $0)) }
        #expect(opening == nil)
    }

    @Test
    func `the line also stays until then when the next reading has no work calendar`() {
        var next = scenario
        next.removeCalendar(Scenario.work)
        let scale = StripScale(.resting(on: Self.monday))
        let picture = next.picture.replacing(scenario.picture, on: scale)
        var pose = Pose.resting(on: Self.monday).with(.renewal, 0)
        pose.tellsOfLastFacts = true
        #expect(drawing(picture, pose) == drawing(scenario.picture, pose))
        #expect(!drawing(picture, pose).blocks.isEmpty)
    }

    @Test
    func `on the way to a changed week the line keeps what was known, with the figures`() throws {
        let picture = try change()
        var pose = Pose.resting(on: Self.monday).with(.renewal, 0)
        pose.tellsOfLastFacts = true
        #expect(picture.times(of: Self.week, for: nil, in: pose)?.days[3].blocks.isEmpty == true)
        #expect(drawing(picture, pose) == drawing(scenario.picture, pose))
        pose.tellsOfLastFacts = false
        #expect(picture.times(of: Self.week, for: nil, in: pose)?.days[3].blocks.count == 1)
    }
}
