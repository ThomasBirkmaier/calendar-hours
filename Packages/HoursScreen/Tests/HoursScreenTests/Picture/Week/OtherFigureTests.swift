import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The ways between the opened week and another open figure, with the springs of the screen.
struct OtherFigureTests {
    private static let figures = [
        Place.Open.hours(.month), .hours(.year), .attendance(.week), .attendance(.month),
        .attendance(.year),
    ]
    /// These figures and what opens below the rows of month and year.
    private static let others =
        figures + [.others(.week), .others(.month), .other(.init("Sport"), .week)]
    private static let sizes = [
        Size(width: 375, height: 667), Size(width: 440, height: 700),
        Size(width: 440, height: 860),
    ]

    private let facts: Facts
    private let picture: WeekPicture

    init() {
        var scenario = Scenario()
        let monday = Day(12, 10, 2_026)
        scenario.addOrdinaryDays(monday...monday.advanced(by: 4))
        scenario.add("Project", on: monday.advanced(by: 5), at(17)..<at(20))
        facts = scenario.facts
        picture = scenario.weekPicture()
    }

    /// Returns each frame of the way from one open figure to another one.
    private func poses(from: Place.Open, to goal: Place.Open, in room: Room) -> [Pose] {
        var screen = Screen(facts, room: room)
        screen.take(.tap(from), at: start)
        let rest = start + 10
        screen.take(.tap(goal), at: rest)
        return stride(from: 0, to: 0.7, by: frame + frame).map { screen.pose(at: rest + $0) }
    }

    private func drawing(_ pose: Pose, in room: Room) -> WeekDrawing {
        picture.drawing(pose, in: room, nil, width: Ruler.width(of:_:))
    }

    @Test(arguments: sizes, others)
    func `no day lies on the row of the month, and the strip on none of the year`(
        size: Size,
        other: Place.Open,
    ) {
        let room = Room(size: size)
        for (from, goal) in [(Place.Open.hours(.week), other), (other, .hours(.week))] {
            for pose in poses(from: from, to: goal, in: room) {
                let heights = room.heights(pose)
                let lowest = drawing(pose, in: room).blocks.map(\.bottom).max() ?? 0
                #expect(lowest <= heights.month)
                #expect(heights.strip >= heights.month + heights.row + heights.row - 0.001)
            }
        }
    }

    @Test(arguments: sizes, others)
    func `no frame cuts a day of the week, and each stays at its figure`(
        size: Size,
        other: Place.Open,
    ) {
        let room = Room(size: size)
        for (from, goal) in [(Place.Open.hours(.week), other), (other, .hours(.week))] {
            for pose in poses(from: from, to: goal, in: room) where pose.opening > 0 {
                let edges = room.frames(pose).compactMap(\.block).flatMap(edges(of:))
                let blocks = drawing(pose, in: room).blocks
                for edge in edges {
                    #expect(blocks.allSatisfy { edge.overlap(with: $0) < 0.1 })
                }
            }
        }
    }

    @Test(arguments: figures)
    func `the frame of the open week goes at the head, and the other one comes at its goal`(
        other: Place.Open
    ) {
        let room = Room.usual
        var seen: [Double] = []
        for pose in poses(from: .hours(.week), to: other, in: room) {
            let boxes = room.frames(pose).compactMap(\.block)
            let heights = room.heights(pose)
            let isAtHead = { (box: Box) in box.bottom < heights.figure + 14 }
            let goal = room.frames(pose.with(.opening, 0)).first?.block
            seen.append(zip(room.frames(pose), boxes).first { isAtHead($1) }?.0.opacity ?? 0)
            // The row of the month still moves, but nothing goes up or down to it.
            let tops = [heights.headline - 21, heights.month, heights.month + heights.row]
            #expect(boxes.allSatisfy { box in tops.contains { abs($0 - box.top) < 0.67 } })
            #expect(boxes.filter { !isAtHead($0) }.allSatisfy { $0.left == goal?.left })
        }
        #expect(seen == seen.sorted(by: >) && seen.first == 1 && seen.last == 0)
    }

    /// Returns the four sides of the line on the edges of a box.
    private func edges(of box: Box) -> [Box] {
        [box.left, box.right - 0.333]
            .map { Box(left: $0, top: box.top, width: 0.333, height: box.height) }
            + [box.top, box.bottom - 0.333]
            .map { Box(left: box.left, top: $0, width: box.width, height: 0.333) }
    }
}
