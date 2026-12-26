import Testing

@testable import HoursScreen

struct ColumnsTests {
    private func places(_ columns: Columns) -> [Double] {
        [columns.left, columns.hours, columns.line, columns.share, columns.right]
    }

    private func leaf(_ width: Double) -> Leaf { Room(size: Size(width: width, height: 860)).leaf }

    @Test(arguments: [
        (375.0, [20.0, 259, 270, 281, 355], [20.0, 120, 128, 140, 355]),
        (402.0, [20.0, 286, 297, 308, 382], [20.0, 120, 128, 140, 382]),
        (440.0, [20.0, 306, 320, 334, 420], [20.0, 124, 136, 148, 420]),
    ])
    func `the days on site get more space while they are open`(
        width: Double,
        closed: [Double],
        open: [Double],
    ) {
        let room = Room(size: Size(width: width, height: 860))
        #expect(places(room.columns(Pose())) == closed)
        #expect(places(room.columns(Pose(share: 1))) == open)
        #expect(places(room.columns(Pose(share: 1.1))) == open)
    }

    @Test(arguments: [320.0, 411, 440, 1_600])
    func `the columns stay beside one another on the whole way`(width: Double) {
        let ways = stride(from: 0.0, through: 1, by: 0.01)
            .map { places(Columns(in: leaf(width), open: $0, onSite: 1)) }
        for (one, next) in zip(ways, ways.dropFirst()) {
            #expect(one == one.sorted() && one[2] - one[1] >= 7)
            #expect(zip(one, next).allSatisfy { abs($0 - $1) < width / 80 })
        }
    }

    @Test(arguments: [(375.0, 106.0), (402, 106), (440, 121), (1_000, 121)])
    func `[SR-07caefd9bcf7/AK-wqmj] without days on site the hours have the room of the rates`(
        width: Double,
        away: Double,
    ) {
        let room = Room(size: Size(width: width, height: 860))
        let (with, without) = (room.columns(Pose()), room.columns(Pose(onSite: 0)))
        #expect(without.left == 20 && without.hours == width - 20 && without.right == width - 20)
        // The hairline leaves the screen with all that stands behind it.
        #expect(without.line == width + 1 && without.share == with.share + away)
        #expect(with.shareEnd == with.right && without.shareEnd == with.right + away)
        #expect(without.hours - with.hours > 90)
    }

    @Test(arguments: [0.0, 0.5, 1])
    func `the days on site go out as one piece while the hours take their room`(open: Double) {
        let ways = stride(from: 1.0, through: 0, by: -0.01)
            .map { Columns(in: leaf(402), open: open, onSite: $0) }
        for (one, next) in zip(ways, ways.dropFirst()) {
            #expect(next.share - one.share > 1 && next.hours > one.hours)
            #expect(abs(next.share - next.line - one.share + one.line) < 1e-9)
            #expect(abs(next.shareEnd - next.share - one.shareEnd + one.share) < 1e-9)
            // The hours never come over the hairline, not even beside open days.
            #expect(next.line - next.hours > 7 && next.right == one.right)
        }
    }
}
