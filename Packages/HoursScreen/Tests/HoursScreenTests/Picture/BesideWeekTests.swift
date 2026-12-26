import HoursCore
import Testing

@testable import HoursScreen

/// The upright hairline that parts the hours of the week from its days on site.
struct BesideWeekTests {
    private static let page = Size(width: 860, height: 600)
    private static let sheet = Size(width: 1_120, height: 720)

    @Test(arguments: [1.0, 1.2])
    func `on an iPhone it goes from beside the headline to beside the words below the bar`(
        text: Double
    ) {
        let room = Room(size: Size(width: 440, height: 860), text: text)
        for open in [nil, Place.Open.attendance(.week), .hours(.month), .others(.week)] {
            let pose = Pose.resting(open)
            let (line, heights) = (room.besideWeek(pose), room.heights(pose))
            #expect(abs(line.lowerBound - heights.headline - 14 * text) < 1e-9)
            #expect(abs(line.upperBound - heights.line - 32 * text) < 1e-9)
        }
    }

    @Test
    func `with the week open it ends beside the figures`() {
        for room in [Room.usual, .window(440)] {
            let pose = Pose.resting(.hours(.week))
            #expect(room.besideWeek(pose).upperBound == room.heights(pose).figure)
        }
    }

    @Test(arguments: [Size(width: 440, height: 700), page, sheet])
    func `in a window it begins at the top of the figure`(window: Size) {
        let room = Room.window(window)
        let pose = Pose.resting(in: room.arrangement)
        #expect(room.besideWeek(pose).lowerBound == room.heights(pose).headline - 11)
    }

    @Test(arguments: [page, sheet], [nil, Place.Open.hours(.week), .attendance(.week)])
    func `where the days always stand it ends below the bar`(window: Size, open: Place.Open?) {
        let room = Room.window(window)
        let pose = Pose.resting(open, in: room.arrangement)
        #expect(room.besideWeek(pose).upperBound == room.heights(pose).line + 3)
    }

    @Test
    func `on each way it has a beginning above its end`() {
        let room = Room.window(700)
        let open = Pose.resting(.hours(.week)).with(.opening, 1.1)
        for pose in (0...20).map({ open.with(.page, Double($0) / 20) }) {
            let line = room.besideWeek(pose)
            #expect(line.lowerBound < line.upperBound)
        }
    }
}
