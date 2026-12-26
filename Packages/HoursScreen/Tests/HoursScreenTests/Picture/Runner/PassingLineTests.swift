import HoursCore
import Testing

@testable import HoursScreen

/// The line above a week that misses its target by half an hour, while the week passes a rim, in
/// which its days rise.
struct PassingLineTests {
    private static let step = 0.5
    private let today = Day(14, 10, 2_026)

    private func isTarget(_ mark: Mark) -> Bool {
        mark.weight == Pixels.sharpest.width(Design.Line.target)
    }

    /// Returns where the space of the days ends at a place between its sides.
    private func top(of space: Mark, at place: Double) -> Double {
        let edge = space.points.filter { $0.top < 500 }
        return zip(edge, edge.dropFirst())
            .first { $0.left <= place && place < $1.left }
            .map { $0.top.mixed(with: $1.top, place.part(of: $0.left...$1.left)) }
            ?? space.block?.top ?? 0
    }

    /// Returns how long the line in the glass is where at least three of its pixels are seen.
    private func length(in runner: Runner) -> Double {
        guard let place = runner.marks.firstIndex(where: isTarget) else { return 0 }
        let line = runner.marks[place].line
        let start = max(line[0].left, runner.box.left)
        let places = stride(from: start, to: min(line[1].left, runner.box.right), by: Self.step)
        let free = places.count { top(of: runner.marks[place + 1], at: $0) > line[0].top + 0.3 }
        return Double(free) * Self.step
    }

    @Test(arguments: [nil, Place.Open.hours(.month)])
    func `most of the line of a small miss is always seen`(open: Place.Open?) {
        let week = Weeks.number(of: today)
        let picture = StripPicture([week: .of([(35.5, .home)])], today: today)
        for away in stride(from: 0.0, through: 1.2, by: 0.05) {
            let pose = Pose.resting(open, on: today).with(.week, Double(week) + away)
            let scale = StripScale(pose)
            let runner = picture.runner(on: scale)
            // Beside the glass nothing covers the line.
            let start = picture.marks(on: scale).first(where: isTarget)?.line.first?.left
            let beside = max(runner.box.left - (start ?? .infinity), 0)
            #expect(length(in: runner) + beside > scale.columnWidth * 0.8)
        }
    }
}
