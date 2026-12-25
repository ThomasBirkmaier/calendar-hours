import HoursCore
import Testing

@testable import HoursScreen

/// The picture at rest in a window with a toolbar of 52, as the table “To test against” of
/// docs/design/mac.md has it, row for row.
struct WindowTests {
    /// A window and its numbers in the order of the table: the size of the figure and its foot, the
    /// foot of the times, the upper edge of the first day, the height of a day, the upper edge of
    /// the strip, the line of the columns, the index line, a week on the strip and in a year of 53,
    /// and the size of the figure without days on site.
    ///
    /// In the column no days stand at rest.
    private typealias Row = (window: Size, numbers: [Double?])

    private static let rows: [Row] = [
        (
            Size(width: 400, height: 600),
            [82, 70.7, nil, nil, nil, 329, 493, 200, 52, 7.1, 90.2],
        ),
        (
            Size(width: 440, height: 700),
            [90.2, 85.2, nil, nil, nil, 406.2, 592, 220, 56, 7.5, 99.2],
        ),
        (
            Size(width: 440, height: 944),
            [92.1, 108.2, nil, nil, nil, 588, 832, 220, 56, 7.5, 101.4],
        ),
        (
            Size(width: 860, height: 600),
            [72, 59.3, 94.3, 107.3, 30.5, 356, 488, 430, 48, 15.3, 77.5],
        ),
        (
            Size(width: 756, height: 944),
            [108, 96.5, 148.5, 161.5, 58.1, 588, 832, 378, 50.6, 13.4, 118.8],
        ),
        (
            Size(width: 1_120, height: 720),
            [94.1, 84.7, 130.2, 143.2, 46.5, 390.3, 608, 715, 48, 20.2, 103.5],
        ),
        (
            Size(width: 1_512, height: 944),
            [123.9, 121.1, 179, 192, 64, 539.3, 832, 956, 61.3, 27.6, 136.2],
        ),
        (
            Size(width: 2_560, height: 1_400),
            [144, 225.7, 283.7, 296.7, 92, 894, 1_288, 1_480, 64, 47.4, 158.4],
        ),
    ]

    @Test(arguments: rows)
    func `everything stands where the design has it`(window: Size, numbers: [Double?]) {
        let room = Room.window(window)
        let pose = Pose.resting(in: room.arrangement)
        let heights = room.heights(pose)
        let (days, scale) = (room.opening(.rows(5), pose), room.scale(nil))
        let found = [
            heights.figureSize, heights.figure, days.top - 13, days.top, days.row,
            scale.frame.top, scale.frame.bottom, scale.cursor, scale.width,
            room.scale(.hours(.year)).width, room.heights(pose.with(.onSite, 0)).figureSize,
        ]
        for (value, number) in zip(found, numbers) {
            if let number { #expect(abs(value - number) < 0.051) }
        }
        #expect(room.fits && numbers.count == found.count)
        #expect(room.arrangement.isWide == (numbers[2] != nil))
    }
}
