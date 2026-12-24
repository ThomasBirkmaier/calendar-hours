import Testing

@testable import HoursScreen

struct ColumnsTests {
    private func places(_ columns: Columns) -> [Double] {
        [columns.left, columns.hours, columns.line, columns.share, columns.right]
    }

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
            .map { places(Columns(width: width, open: $0)) }
        for (one, next) in zip(ways, ways.dropFirst()) {
            #expect(one == one.sorted() && one[2] - one[1] >= 7)
            #expect(zip(one, next).allSatisfy { abs($0 - $1) < width / 80 })
        }
    }
}
