import HoursCore
import Testing

@testable import HoursScreen

/// How much of the events of an other calendar is seen.
struct EventListTests {
    /// The space for the rows has a height of 177.98.
    private let room = Room(size: Size(width: 402, height: 778))
    private var rows: EventGrid { room.eventGrid(Pose(events: 1), in: .week) }

    @Test
    func `a list that has room is seen whole`() {
        let list = rows.list(of: [1, 2, 1], below: 0)
        #expect(list.top == rows.space.top && list.height == 3 * 34 + 19)
        #expect(list.left == rows.space.left && list.width == rows.space.width)
        #expect(rows.list(of: [], below: 0).height == 0)
    }

    @Test(
        arguments: [
            ([1, 1, 1, 1, 1, 1, 1], 4 * 34 + 22), ([2, 2, 2, 2], 2 * 53 + 41),
            ([1, 1, 1, 1, 2, 2], 4 * 34 + 41), ([9, 9], 22 + 8 * 19),
            ([1, 3, 3, 3], 34 + 72 + 60),
        ] as [([Int], Double)]
    )
    func `a list that goes on ends with the foot of a line`(lines: [Int], height: Double) {
        #expect(rows.list(of: lines, below: 0).height == height)
        #expect(height <= rows.space.height)
    }

    @Test
    func `the name of the calendar takes the room that it needs above the list`() {
        let list = rows.list(of: [1, 1, 1, 1, 1], below: 2)
        #expect(list.top == rows.space.top + 53 && list.height == 3 * 34 + 22)
    }

    @Test(arguments: [0.9, 1, 1.45])
    func `a row is as high as its lines and stands on the foot of the first one`(text: Double) {
        let grid = Room(size: Size(width: 440, height: 860), text: text)
            .eventGrid(Pose(events: 1), in: .week)
        #expect(abs(grid.height(ofRow: 1) - 34 * text) < 1e-6)
        #expect(abs(grid.height(ofRow: 3) - (34 + 2 * 19) * text) < 1e-6)
        #expect(abs(grid.height(of: [1, 3, 2]) - (3 * 34 + 3 * 19) * text) < 1e-6)
        #expect(grid.height(of: []) == 0)
        #expect(abs(grid.foot - 22 * text) < 1e-6)
    }

    @Test
    func `on the way it is known how high the space becomes`() {
        let rest = rows.space.height
        #expect(rows.whole == rest)
        for way in [0.0, 0.3, 0.8] {
            let grid = room.eventGrid(Pose(events: way), in: .week)
            #expect(grid.whole == rest && grid.space.height < rest)
        }
    }

    @Test
    func `on the way the list is no higher than its space`() {
        let ways = stride(from: 0.0, through: 1, by: 0.01)
            .map { way in
                let grid = room.eventGrid(Pose(events: way), in: .month)
                return (grid.space.height, grid.list(of: [1, 1, 1, 1, 1, 1], below: 0).height)
            }
        #expect(ways.allSatisfy { $1 == min($0, 158) })
        let settings = room.eventGrid(Pose(settings: 0.9, events: 0.1), in: .month)
        #expect(settings.space.height == 0 && settings.list(of: [1], below: 1).height == 0)
    }

    @Test
    func `a line that has no room at all is cut`() {
        let lines = Lines(row: 34, line: 19, foot: 5)
        #expect(lines.seen(of: [1, 1], in: 20) == 20 && lines.seen(of: [1], in: -3) == 0)
    }
}
