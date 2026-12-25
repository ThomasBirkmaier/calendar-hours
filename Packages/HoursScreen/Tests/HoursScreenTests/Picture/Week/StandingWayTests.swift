import HoursCore
import Testing

@testable import HoursScreen

/// The week on its way from one arrangement to the next one.
struct StandingWayTests {
    private let monday = Day(12, 10, 2_026)

    /// Returns a window whose pixels are so fine that nothing jumps from one to the next one.
    private func window(_ width: Double) -> Room {
        Room(size: Size(width: width, height: 668), density: 60, hasTitleBar: true)
    }

    /// Returns where something jumps while one of the numbers of a pose goes from 0 to 1.
    private func jump(_ part: Pose.Part, from pose: Pose, _ scenario: Scenario) -> Double? {
        let room = window(part == .page ? 760 : 1_120)
        let picture = scenario.weekPicture(monday, monday.advanced(by: 7))
        return Seen.jump(from: 0, to: 1) { way in
            picture.drawing(pose.with(part, way), in: room, nil, width: Ruler.width(of:_:))
        }
    }

    @Test(arguments: [(0, 0.0), (3, 1), (5, 0.4)])
    func `nothing jumps on the way from the column to the page`(
        seed: Int,
        opening: Double,
    ) throws {
        let pose = Pose.resting().with(.opening, opening)
        #expect(try jump(.page, from: pose, .invented(seed)) == nil)
    }

    @Test(arguments: [(1, 0.0), (2, 0), (4, 0.4)])
    func `nothing jumps on the way from the page to the sheet, also between two weeks`(
        seed: Int,
        week: Double,
    ) throws {
        let start = Pose.resting(in: .page)
        let pose = start.with(.week, start.week + week)
        #expect(try jump(.sheet, from: pose, .invented(seed, weeks: 2)) == nil)
    }
}
