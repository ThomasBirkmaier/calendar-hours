import Testing

@testable import HoursScreen

/// The heights with the days on site or the settings open.
struct RoomStatesTests {
    private static let sizes = [
        Size(width: 390, height: 640), Size(width: 440, height: 620),
        Size(width: 440, height: 700), Size(width: 402, height: 780),
        Size(width: 440, height: 860), Size(width: 900, height: 1_600),
    ]

    @Test(arguments: sizes)
    func `the days on site take the space of the other calendars for the strip`(size: Size) {
        let room = Room(size: size)
        let open = room.heights(Pose(share: 1))
        #expect(open.strip == room.rest.others + 6)
        #expect(room.strip(Pose(share: 1)).height > room.strip(Pose()).height)
        let rows = [
            open.headline, open.figure, open.line, open.month.top, open.month.height, open.others,
        ]
        let rest = room.rest
        #expect(
            rows == [
                rest.headline, rest.figure, rest.line, rest.month.top, rest.month.height,
                rest.others,
            ]
        )
    }

    @Test
    func `a swing beyond the days on site does not move the strip`() {
        let room = Room(size: Self.sizes[4])
        #expect(room.heights(Pose(share: 1.1)) == room.heights(Pose(share: 1)))
        #expect(room.heights(Pose(share: -0.1)) == room.rest)
    }

    @Test(arguments: [
        (Size(width: 390, height: 640), 451.0), (Size(width: 440, height: 700), 474.0),
    ])
    func `in the settings week, month and year are three lines that stand on the strip`(
        size: Size,
        strip: Double,
    ) {
        let room = Room(size: size)
        let open = room.heights(Pose(settings: 1))
        #expect(abs(open.strip - strip) < 0.1 && open.others == open.strip)
        #expect(open.year.bottom == open.strip && open.month.height == open.month.height.rounded())
        // The label of the week and its figure stand in one line of text.
        #expect(abs(open.headline - open.figure) < 1e-6 && open.figureSize == 17)
        #expect(
            open.headline > open.month.top - open.month.height && open.headline < open.month.top
        )
        #expect(open.line > open.headline && abs(open.month.top - open.line - 3) < 1e-6)
    }

    @Test(arguments: sizes)
    func `the sentences of the settings fit above the lines`(size: Size) {
        let open = Room(size: size).heights(Pose(settings: 1))
        let lines = open.month.top - open.month.height
        // Where it gets tight, first the strip gives way and then the lines of the text.
        #expect(lines >= 8 * 37 + 46 + 8)
        #expect(Room(size: size).strip(Pose(settings: 1)).height >= 80)
        #expect(lines >= 8 * 42 + 46 + 8 || Room(size: size).base - open.strip == 80)
    }

    @Test(arguments: [
        (Size(width: 375, height: 667), 42.0), (Size(width: 390, height: 640), 39.5),
        (Size(width: 402, height: 778), 48.5), (Size(width: 402, height: 874), 52.0),
        (Size(width: 440, height: 700), 42.0),
        (Size(width: 440, height: 860), 52.0), (Size(width: 440, height: 560), 37.0),
    ])
    func `a line of the sentences takes the space that there is, within limits`(
        size: Size,
        expected: Double,
    ) {
        #expect(Room(size: size).sentenceLine == expected)
    }

    @Test(arguments: [1.0, 1.2, 1.35])
    func `eight lines of the sentences and the links fit above the lines at every size of text`(
        text: Double
    ) {
        for size in Self.sizes {
            let room = Room(size: size, text: text)
            guard room.fits else { continue }
            let open = room.heights(Pose(settings: 1))
            #expect(
                8 * room.sentenceLine + 46 * text + 8 <= open.month.top - open.month.height + 1e-6
            )
            #expect(room.sentenceLine >= 37 * text - 0.5)
        }
    }

    @Test(arguments: [
        (Size(width: 375, height: 647), 9.6), (Size(width: 375, height: 667), 14.6),
        (Size(width: 440, height: 620), 0.0), (Size(width: 440, height: 700), 6.6),
        (Size(width: 440, height: 860), 0.0),
    ])
    func `only where the picture hardly fits, larger text pushes the last line below the edge`(
        size: Size,
        expected: Double,
    ) {
        var most = 0.0
        for percent in 100...150 {
            let room = Room(size: size, text: Double(percent) / 100)
            guard room.fits else { break }
            let over = 8 * room.sentenceLine + 40 * room.text - room.sentences.height
            // With text of the default size, the whole line is in sight.
            #expect(over <= 0 || percent > 100)
            most = max(most, over)
        }
        #expect(abs(most - expected) < 0.1)
    }

    @Test
    func `the lines of the settings grow with the text`() {
        let size = Size(width: 900, height: 1_600)
        let (plain, large) = (Room(size: size), Room(size: size, text: 2))
        #expect(plain.settings.month.height == 31 && large.settings.month.height == 62)
        #expect(large.settings.figureSize == 34)
    }

    @Test
    func `the figure first gets small below its label and only then comes up beside it`() {
        let room = Room(size: Self.sizes[4])
        let ways = [0.0, 0.12, 0.45, 0.72, 0.95, 1].map { room.heights(Pose(settings: $0)) }
        let rest = room.rest
        #expect(ways[0] == rest && ways[1].figureSize == rest.figureSize)
        #expect(ways[3].figureSize == 17 && ways[2].figureSize > 17)
        let below = ways.map { $0.figure - $0.headline }
        #expect(below.prefix(3).allSatisfy { abs($0 - below[0]) < 1e-6 })
        #expect(below[3] < below[2] && below[3] > 0 && abs(below[4]) < 1e-6)
    }

    @Test(arguments: [Pose.Part.opening, .list, .events])
    func `the rows get narrow for all that needs room below them`(part: Pose.Part) {
        let room = Room(size: Self.sizes[3])
        let way = [0, 0.1, 0.5, 1].map { room.heights(Pose().with(part, $0)) }
        #expect(way.first?.narrowing == 0 && way.last?.narrowing == 1)
        for heights in way {
            let open = room.open(onSite: 1).month.height
            let row = room.rest.month.height.mixed(with: open, heights.narrowing)
            #expect(abs(heights.month.height - row) < 1e-9)
        }
        let others = [Pose(share: 1), Pose(settings: 1)].map { room.heights($0).narrowing }
        #expect(others == [0, 0])
    }

    @Test(arguments: sizes)
    func `nothing leaps on the way to any state`(size: Size) {
        let room = Room(size: size)
        for part in [Pose.Part.opening, .share, .list, .events, .settings] {
            let ways = stride(from: 0.0, through: 1, by: 0.01)
                .map { room.heights(Pose().with(part, $0)) }
            for (one, next) in zip(ways, ways.dropFirst()) {
                #expect(
                    abs(one.strip - next.strip) < 10 && abs(one.month.top - next.month.top) < 15
                )
                #expect(abs(one.figure - next.figure) < 30)
                #expect(next.year.bottom <= next.strip + 1e-6)
            }
        }
    }
}
