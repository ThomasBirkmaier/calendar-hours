import HoursCore
import Testing

@testable import HoursScreen

/// The picture in a window with a toolbar of 52, as the table “To test against” of
/// docs/design/mac.md has it, row for row.
struct WindowTests {
    /// The numbers of a row in the order of the table: the size of the figure and its foot, the
    /// upper edge of the strip, the line of the columns, the index line, a week on the strip and in
    /// a year of 53, and the size of the figure without days on site.
    private typealias Row = (window: Size, numbers: [Double])

    private static let columns: [Row] = [
        (Size(width: 400, height: 600), [82, 70.7, 329, 493, 200, 52, 7.1, 90.2]),
        (Size(width: 440, height: 700), [90.2, 85.2, 406.2, 592, 220, 56, 7.5, 99.2]),
        (Size(width: 440, height: 944), [92.1, 108.2, 588, 832, 220, 56, 7.5, 101.4]),
    ]

    private let day = Day(14, 10, 2_026)

    private func room(_ window: Size) -> Room {
        Room(size: Size(width: window.width, height: window.height - 52), hasTitleBar: true)
    }

    /// Returns the scale of the strip at rest with something open.
    private func scale(_ open: Place.Open?, in room: Room) -> StripScale {
        let pose = Pose.resting(open, on: day)
        return StripScale(pose, telling: day, in: room.stripSpace(pose), on: room.pixels)
    }

    @Test(arguments: columns)
    func `a narrow window is the phone with other sizes`(window: Size, numbers: [Double]) {
        let room = room(window)
        let (heights, scale) = (room.heights(Pose()), scale(nil, in: room))
        let found = [
            heights.figureSize, heights.figure, scale.frame.top, scale.frame.bottom, scale.cursor,
            scale.width, self.scale(.hours(.year), in: room).width,
            room.heights(Pose(onSite: 0)).figureSize,
        ]
        #expect(room.fits && zip(found, numbers).allSatisfy { abs($0 - $1) < 0.051 }, "\(found)")
    }
}
