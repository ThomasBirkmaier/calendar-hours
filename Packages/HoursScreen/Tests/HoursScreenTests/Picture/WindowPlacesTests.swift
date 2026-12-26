import HoursCore
import Testing

@testable import HoursScreen

/// The columns and the rows at rest in a window with a toolbar of 52, as the last two tables of “To
/// test against” in docs/design/mac.md have them, row for row.
struct WindowPlacesTests {
    /// For the week, a month and a year: where the hours begin and end, and where the days on site
    /// begin and end.
    private static let columns: [(window: Size, places: [[Double]])] = [
        (
            Size(width: 400, height: 600),
            [[20, 284, 306, 380], [20, 284, 306, 380], [20, 284, 306, 380]],
        ),
        (
            Size(width: 440, height: 700),
            [[20, 306, 334, 420], [20, 306, 334, 420], [20, 306, 334, 420]],
        ),
        (
            Size(width: 440, height: 944),
            [[20, 306, 334, 420], [20, 306, 334, 420], [20, 306, 334, 420]],
        ),
        (
            Size(width: 860, height: 600),
            [[28, 628.6, 668.6, 832], [28, 299, 327, 407], [453, 724, 752, 832]],
        ),
        (
            Size(width: 756, height: 944),
            [
                [25.7, 546.7, 586.7, 730.3], [25.7, 263.8, 287.1, 357.9],
                [398.1, 636.2, 659.6, 730.3],
            ],
        ),
        (
            Size(width: 1_120, height: 720),
            [
                [26.7, 534.3, 574.3, 687.8], [741.7, 979.3, 1_010, 1_093.7],
                [741.7, 979.3, 1_010, 1_093.7],
            ],
        ),
        (
            Size(width: 1_512, height: 944),
            [[56, 716, 756, 916], [996, 1_300, 1_344, 1_456], [996, 1_300, 1_344, 1_456]],
        ),
        (
            Size(width: 2_560, height: 1_400),
            [
                [580, 1_240, 1_280, 1_440], [1_520, 1_824, 1_868, 1_980],
                [1_520, 1_824, 1_868, 1_980],
            ],
        ),
    ]

    /// The height of a block and the size of the days on site of the week, then a month and a year.
    ///
    /// Of each of these: the name with its foot, the hours with theirs, their target, the days on
    /// site and the bars.
    private static let rows: [(window: Size, numbers: [Double?])] = [
        (
            Size(width: 400, height: 600),
            [nil, 26, 20, 172.3, 20, 172.3, 20, 20, 185.3, 20, 237.9, 20, 237.9, 20, 20, 250.9],
        ),
        (
            Size(width: 440, height: 700),
            [nil, 26, 20, 212.4, 20, 212.4, 20, 20, 225.4, 20, 293.7, 20, 293.7, 20, 20, 306.7],
        ),
        (
            Size(width: 440, height: 944),
            [nil, 26, 20, 300.5, 20, 300.5, 20, 20, 313.5, 20, 421.4, 20, 421.4, 20, 20, 434.4],
        ),
        (
            Size(width: 860, height: 600),
            [
                18.9, 34, 18.5, 313.5, 18.5, 313.5, 18.5, 18.5, 326.5, 18.5, 313.5, 18.5, 313.5,
                18.5, 18.5, 326.5,
            ],
        ),
        (
            Size(width: 756, height: 944),
            [
                34, 34, 17.6, 536.5, 17.6, 536.5, 17.6, 17.6, 549.5, 17.6, 536.5, 17.6, 536.5, 17.6,
                17.6, 549.5,
            ],
        ),
        (
            Size(width: 1_120, height: 720),
            [28.8, 34, 20, 27.3, 31, 84.7, 19.2, 24.8, 101.7, 18, 173.3, 24.3, 205, 17, 19.4, 218],
        ),
        (
            Size(width: 1_512, height: 944),
            [34, 34, 20, 42, 36, 121.1, 22.3, 28.8, 143, 18, 238.3, 28, 272.7, 17.3, 22.4, 285.7],
        ),
        (
            Size(width: 2_560, height: 1_400),
            [
                34, 34, 20, 132, 36, 225.7, 22.3, 28.8, 247.7, 18, 371.1, 28, 405.4, 17.4, 22.4,
                418.4,
            ],
        ),
    ]

    @Test(arguments: columns)
    func `everything begins and ends where the design has it`(window: Size, places: [[Double]]) {
        let room = Room.window(window)
        let pose = Pose.resting(in: room.arrangement)
        for (unit, ends) in zip([Period.Unit.week, .month, .year], places) {
            let leaf = room.columns(pose, of: unit)
            let found = [leaf.left, leaf.hours, leaf.share, leaf.shareEnd]
            #expect(zip(found, ends).allSatisfy { abs($0 - $1) < 0.051 }, "\(unit)")
            #expect(leaf.right == leaf.shareEnd)
        }
    }

    @Test(arguments: rows)
    func `each text has the size and the foot that the design has`(
        window: Size,
        numbers: [Double?],
    ) {
        let room = Room.window(window)
        let pose = Pose.resting(in: room.arrangement)
        let heights = room.heights(pose)
        let found =
            [room.opening(.rows(5), pose).block, heights.shareSize]
            + [heights.month, heights.year]
            .flatMap { row in
                [
                    row.nameSize, row.top + row.name, row.figureSize, row.top + row.figure,
                    row.targetSize, row.shareSize, row.top + row.bar,
                ]
            }
        for (index, (value, number)) in zip(found, numbers).enumerated() {
            // With a commute calendar the texts and the bar of a year stand 10 higher in a sheet.
            let way = room.arrangement == .sheet && [10, 12, 15].contains(index) ? 10.0 : 0
            if let number { #expect(abs(value + way - number) < 0.051, "\(index)") }
        }
        #expect(numbers.count == found.count)
    }

    @Test(arguments: [
        Size(width: 756, height: 944), Size(width: 860, height: 600),
        Size(width: 1_120, height: 720), Size(width: 2_560, height: 1_400),
    ])
    func `a year of days begins behind the letters of its weekdays`(window: Size) {
        let year = Room.window(window).scale(.attendance(.year))
        let first = year.middle(of: Int(year.pose.firstWeek)) - year.width / 2
        #expect(abs(first - 34) < 0.051)
    }

    @Test(arguments: [(600.0, 113.2), (664, 128), (1_000, 180), (1_023, 180)])
    func `the days on site of the week go with the width of the window`(
        width: Double,
        share: Double,
    ) {
        // One with 600 is a column, and one with 664 is still a page while it gets narrower.
        let pose = Pose.resting(in: width < 664 ? .column : .page)
        let leaf = Room.window(width).columns(pose)
        #expect(abs(leaf.shareEnd - leaf.share - share) < 1e-9)
    }

    @Test
    func `a column that a wide window leaves behind has days on site of 150 at most`() {
        let shares = [440.0, 640, 816, 817, 1_120].map { Room.window($0).leaf.share }
        #expect(zip(shares, [86, 120, 149.92, 150, 150]).allSatisfy { abs($0 - $1) < 1e-9 })
    }

    @Test(arguments: [
        Size(width: 400, height: 600), Size(width: 440, height: 700),
        Size(width: 440, height: 944),
    ])
    func `the opened week of a narrow window hangs from the toolbar`(window: Size) {
        let room = Room.window(window)
        // With days on site the time with the commute has 16 between the figure and the times.
        for (onSite, places) in [(1.0, [19.0, 46, 93, 106]), (0, [19, 46, 77, 90])] {
            let open = Pose.resting(.hours(.week)).with(.onSite, onSite)
            let (heights, days) = (room.heights(open), room.opening(.rows(5), open))
            let found = [heights.headline, heights.figure, days.top - 13, days.top]
            #expect(zip(found, places).allSatisfy { abs($0 - $1) < 1e-9 })
            #expect((46...60).contains(heights.month.height))
        }
    }
}
