import Testing

@testable import HoursScreen

/// The heights as the final draft of the design has them.
struct RoomDesignTests {
    /// The sizes of the text of the hours, of the target and of the days on site.
    private func sizes(_ heights: Heights) -> [Double] {
        [heights.figureSize, heights.targetSize, heights.shareSize]
            .map { ($0 * 10).rounded() / 10 }
    }

    @Test(arguments: [
        (Size(width: 375, height: 667), 78.5, [29.32, 104.87, 137.74, 188.54, 69.35, 327.24]),
        (Size(width: 390, height: 640), 84.7, [27.95, 105.96, 136.54, 183.9, 65, 313.89]),
        (Size(width: 402, height: 874), 91.2, [37.9, 135.55, 182.72, 254.98, 96.52, 448.03]),
        (Size(width: 440, height: 700), 92.1, [30.09, 116.7, 150.85, 203.57, 71.78, 347.13]),
        (Size(width: 440, height: 860), 92.1, [37.02, 134.03, 179.74, 249.79, 93.73, 437.26]),
        (Size(width: 440, height: 956), 92.1, [42.78, 148.43, 203.74, 288.19, 111.97, 512.14]),
    ])
    func `at rest everything stands where the design has it`(
        size: Size,
        figure: Double,
        expected: [Double],
    ) {
        let rest = Room(size: size).heights(Pose())
        let heights = [
            rest.headline, rest.figure, rest.line, rest.month.top, rest.month.height, rest.others,
        ]
        #expect(zip(heights, expected).allSatisfy { abs($0 - $1) < 0.02 })
        #expect(sizes(rest) == [figure, 28, 26])
    }

    @Test(arguments: [
        (Size(width: 375, height: 647), [47.72, 278.64, 303.64, 440.32]),
        (Size(width: 402, height: 778), [56.05, 336.48, 361.48, 548.45]),
        (Size(width: 440, height: 860), [60, 369.79, 394.79, 620]),
    ])
    func `above the events of a calendar everything stands where the design has it`(
        size: Size,
        expected: [Double],
    ) {
        let open = Room(size: size).heights(Pose(events: 1))
        let heights = [open.month.height, open.others, open.calendars, open.strip]
        #expect(zip(heights, expected).allSatisfy { abs($0 - $1) < 0.02 })
    }

    @Test
    func `the hours are never so large that they reach the days on site`() {
        for width in stride(from: 320.0, through: 1_000, by: 20) {
            for text in [1, 1.4] {
                let room = Room(size: Size(width: width, height: 956), text: text)
                let columns = room.columns(Pose())
                let space = columns.hours - columns.left
                #expect(room.rest.figureSize * 2.127 + 74 * text <= space + 2.001)
                #expect(room.rest.figureSize <= 112 * text)
            }
        }
        #expect(Room(size: Size(width: 1_000, height: 956)).rest.figureSize == 112)
    }

    @Test(arguments: [
        (Size(width: 440, height: 956), 1.0, 101.4), (Size(width: 402, height: 874), 1, 100.3),
        (Size(width: 375, height: 812), 1, 86.4), (Size(width: 375, height: 647), 1, 81.6),
        (Size(width: 1_000, height: 956), 1, 123.2), (Size(width: 440, height: 956), 1.3, 87.1),
    ])
    func `without days on site the hours are a tenth larger, as far as the headline lets them`(
        size: Size,
        text: Double,
        figure: Double,
    ) {
        let room = Room(size: size, text: text)
        let (with, without) = (room.heights(Pose()), room.heights(Pose(onSite: 0)))
        #expect((without.figureSize * 10).rounded() / 10 == figure)
        #expect(without.figure - without.figureSize * 0.727 - with.headline >= 15 * text - 1e-6)
        // Nothing else has another height, and no other state another figure.
        var same = without
        same.figureSize = with.figureSize
        #expect(same == with)
        // Half way it has half of the difference.
        let half = room.heights(Pose(onSite: 0.5)).figureSize
        #expect(abs(half * 2 - with.figureSize - without.figureSize) < 1e-9)
        for part in [Pose.Part.opening, .share, .settings] {
            let sizes = [1.0, 0].map { room.heights(Pose(onSite: $0).with(part, 1)).figureSize }
            #expect(abs(sizes[0] - sizes[1]) < 1e-9)
        }
    }

    @Test
    func `the days on site become the large figure while they are open`() {
        let small = Room(size: Size(width: 390, height: 640))
        let large = Room(size: Size(width: 440, height: 860))
        #expect(sizes(small.heights(Pose(share: 1))) == [27, 15, 74.6])
        #expect(sizes(large.heights(Pose(share: 1))) == [27, 15, 88.3])
        #expect(sizes(large.heights(Pose(opening: 1))) == [44, 21, 26])
        #expect(sizes(large.heights(Pose(settings: 1))) == [17, 17, 17])
        // Never larger than the hours were.
        let wide = Room(size: Size(width: 1_000, height: 956))
        #expect(wide.heights(Pose(share: 1)).shareSize == wide.rest.figureSize)
    }

    @Test
    func `the text of a row, its line and the note below it stand below one another`() {
        let room = Room(size: Size(width: 440, height: 860))
        let rest = room.heights(Pose())
        #expect(abs(rest.month.name - ((rest.month.height - 54) / 2 + 15.5)) < 1e-6)
        #expect(rest.month.bar == rest.month.name + 13 && rest.month.note == rest.month.name + 36)
        #expect(rest.month.note < rest.month.height)
        let open = room.heights(Pose(opening: 1))
        #expect(
            open.month.height == 60 && open.month.name == 29.5
                && open.month.note < open.month.height + 6
        )
        let settings = room.heights(Pose(settings: 1))
        #expect(settings.month.name == settings.month.height / 2 + 6)
        let large = Room(size: Size(width: 1_000, height: 1_600), text: 2).rest
        #expect(abs(large.month.name - ((large.month.height - 108) / 2 + 31)) < 1e-6)
        #expect(large.month.note == large.month.name + 72)
    }
}
