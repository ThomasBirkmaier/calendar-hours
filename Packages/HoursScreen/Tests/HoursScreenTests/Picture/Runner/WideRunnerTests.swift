import HoursCore
import Testing

@testable import HoursScreen

/// The glass in a wide window, and the index line that leads to it.
struct WideRunnerTests {
    private static let windows = [
        Size(width: 756, height: 944), Size(width: 1_120, height: 720),
        Size(width: 2_560, height: 1_400),
    ]

    @Test(arguments: windows)
    func `the glass is the same over a week and over one of a month, and has room in a year`(
        window: Size
    ) {
        let room = Room.window(window)
        let opens = [
            nil, Place.Open.attendance(.week), .hours(.month), .attendance(.month), .hours(.year),
            .attendance(.year),
        ]
        let numbers = opens.map { open in
            let scale = room.scale(open)
            let shape = RunnerShape(on: scale)
            return [
                shape.box.width - scale.width, shape.box.bottom - scale.base, shape.radius,
                shape.rim,
            ]
            .map { ($0 * 10).rounded() / 10 }
        }
        #expect(numbers.prefix(4).allSatisfy { $0 == [8, 26, 14, 9.5] })
        #expect(numbers.suffix(2).allSatisfy { $0 == [8, 5, 9, 5] })
    }

    @Test(arguments: windows, [nil, Place.Open.hours(.month), .hours(.year)])
    func `a finger lets it grow by the same measure as on a phone`(
        window: Size,
        open: Place.Open?,
    ) {
        let room = Room.window(window)
        let resting = RunnerShape(on: room.scale(open)).box
        for grasp in [0, 0.5, 1, 1.2] {
            let shape = RunnerShape(on: room.scale(open, grasp: grasp))
            let side = grasp * (0.4 + 0.022 * resting.width)
            #expect(shape.rest == resting)
            #expect(abs(resting.left - shape.box.left - side) < 1e-6)
            #expect(abs(shape.box.right - resting.right - side) < 1e-6)
            #expect(abs(resting.top - shape.box.top - 7 * grasp) < 1e-6)
        }
    }

    @Test(arguments: windows)
    func `weeks that pass in a year rise in the rims, because at rest none of them lies there`(
        window: Size
    ) {
        let room = Room.window(window)
        let scale = room.scale(.hours(.year))
        let shape = RunnerShape(on: scale)
        let bend = Bend(shape, on: scale)
        let high = Spot(left: shape.box.left + 0.48 * shape.rim, top: scale.base - 100)
        #expect(bend.seen(high).top < high.top - 1)
        // The days of the week that is read end before the rims, those beside it outside the glass.
        let (week, half) = (scale.pose.nearestWeek, scale.columnWidth / 2)
        #expect(scale.middle(of: week) - half > shape.box.left + shape.rim)
        #expect(scale.middle(of: week - 1) + half < shape.box.left)
        #expect(scale.middle(of: week + 1) - half > shape.box.right)
    }

    @Test(arguments: windows)
    func `in a year the index line goes on along the top of the strip to the glass`(
        window: Size
    ) throws {
        let room = Room.window(window)
        let picture = StripPicture([:], today: Day(14, 10, 2_026))
        let pose = Pose.resting(.hours(.year), in: room.arrangement)
        let scale = room.scale(.hours(.year))
        let index = try #require(room.index(pose))
        let line = picture.index(on: scale).sharp(on: room.pixels)
        #expect(line.tone == .edge && line.opacity == 1)
        #expect(index.tone == .edge && room.index(pose.with(.zoom, 0))?.tone == .line)
        #expect(line.line.first?.left == scale.space.cursor)
        #expect(abs((index.line.last?.left ?? 0) - scale.space.cursor) <= 0.5)
        #expect(abs((line.line.last?.left ?? 0) - scale.cursor) <= 0.5)
        #expect(scale.cursor > scale.space.cursor + 40)
        #expect(line.line.allSatisfy { abs($0.top - scale.frame.top) <= 0.5 })
        // Beside a week and a month the glass stands where the line comes down.
        for open in [nil, Place.Open.hours(.month)] {
            #expect(picture.index(on: room.scale(open)).opacity == 0)
        }
    }
}
