import HoursCore
import Testing

@testable import HoursScreen

/// The days of a week that turns from one into any other one.
struct ChangingDaysTests {
    /// What tells a mark from another one.
    private struct Look {
        let isOutlined: Bool
        let opacity: Double
        let numbers: [Double]
        /// Whether hardly anything is seen of it.
        let isFaint: Bool

        init(_ mark: Mark) {
            (isOutlined, opacity) = (mark.isOutlined, mark.opacity)
            let box = [mark.block?.top, mark.block?.bottom, mark.corners?.lower]
            numbers = (box + [mark.dot?.top, mark.radius]).map { $0 ?? 0 }
            isFaint = mark.opacity < 0.09 || (mark.block?.height ?? 2) < 2
        }

        /// Returns whether it is hardly seen, or nearly the same as one of some others.
        func isAmong(_ others: [Self]) -> Bool {
            isFaint
                || others.contains { other in
                    other.isOutlined == isOutlined && abs(other.opacity - opacity) < 0.09
                        && zip(numbers, other.numbers).allSatisfy { abs($0 - $1) < 4 }
                }
        }
    }

    /// The ends of the way of a change and how far it goes from one picture to the next one.
    private static let way = stride(from: 0.0, through: 1, by: 0.01)
    private static let week = 26

    private func marks(_ column: WeekColumn, _ pose: Pose) -> [Mark] {
        ColumnPicture(
            column: column,
            number: Self.week,
            scale: StripScale(pose),
            nearness: Nearness(pose, isOnGlass: true),
        )
        .marks()
    }

    /// Returns the days of a week that changes, at each step of its way.
    private func steps(from last: WeekColumn, to now: WeekColumn, _ pose: Pose) -> [[Mark]] {
        Self.way.map { marks($0 < 1 ? last.mixed(with: now, $0) : now, pose) }
    }

    @Test(arguments: 0..<12, [0.0, 0.3, 1])
    func `nothing in it jumps`(seed: Int, share: Double) {
        let zoom = [0.0, 1, 3, 5][seed % 4]
        var pose = Pose(week: Double(Self.week), zoom: zoom, share: share, hours: 45)
        pose.lastWeek = 52
        let (last, now) = (WeekColumn.invented(seed), WeekColumn.invented(seed + 40))
        for before in [last, now.ungrown] {
            let steps = steps(from: before, to: now, pose).map { $0.map(Look.init) }
            for (one, next) in zip(steps, steps.dropFirst()) {
                #expect(one.allSatisfy { $0.isAmong(next) })
                #expect(next.allSatisfy { $0.isAmong(one) })
            }
        }
    }

    @Test(arguments: 0..<12, [0.1, 0.5, 0.9])
    func `nothing in it jumps when the days on site open meanwhile`(seed: Int, part: Double) {
        let column = WeekColumn.invented(seed).mixed(with: .invented(seed + 40), part)
        let pose = Pose(week: Double(Self.week), hours: 45)
        let jump = Seen.jump(from: 0, to: 1) { share in
            WeekDrawing(marks: marks(column, pose.with(.share, share)), rows: [], note: nil)
        }
        #expect(jump == nil)
    }

    @Test
    func `in the grid a day fades into what it is now`() {
        let last = WeekColumn.of([(0, .open), (8, .home), (8, .onSite)])
        let now = WeekColumn.of([(8, .onSite), (8, .off), (0, .notRecorded)])
        let pose = Pose(week: Double(Self.week), share: 1, hours: 45)
        let marks = steps(from: last, to: now, pose)[25]
        let looks = marks.map { mark in
            (mark.dot?.top ?? mark.block?.level ?? 0, mark.dot == nil, mark.opacity)
        }
        let blocks = looks.filter(\.1).sorted { $0.0 < $1.0 }
        #expect(blocks.map(\.2) == [0.25, 0.75, 0.75])
        let dots = looks.filter { !$0.1 }
        #expect(dots.map(\.2) == [0.75, 0.25, 0.25] && dots.map(\.0) == blocks.map(\.0))
        #expect(marks.compactMap(\.radius) == [1, 3.5, 1])
    }
}
