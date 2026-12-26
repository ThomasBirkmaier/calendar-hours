import Testing

@testable import HoursScreen

struct RoomTests {
    private static let sizes = [
        Size(width: 390, height: 640), Size(width: 440, height: 620),
        Size(width: 440, height: 700), Size(width: 402, height: 780),
        Size(width: 440, height: 860), Size(width: 520, height: 900),
        Size(width: 900, height: 1_600),
    ]

    @Test(arguments: sizes, [0.8, 1])
    func `with usual and with small text everything stands below one another in every state`(
        size: Size,
        text: Double,
    ) {
        let room = Room(size: size, text: text)
        #expect(room.fits)
        for step in 0...100 {
            let pose = Pose(opening: Double(step) / 100)
            let heights = room.heights(pose)
            let order = [
                heights.figure - heights.figureSize * 0.727, heights.figure, heights.month.top,
                heights.year.bottom, heights.strip + 0.001, room.base - 60,
            ]
            #expect(zip(order, order.dropFirst()).allSatisfy { $0 <= $1 })
            let strip = room.strip(pose)
            #expect(strip.top == heights.strip && strip.bottom == room.base)
            #expect(strip.left == 0 && strip.width == size.width)
        }
    }

    @Test(arguments: [(667.0, 177.2), (844, 226), (874, 226), (956, 226)])
    func `on every phone the rows take the space left over and not the strip`(
        height: Double,
        strip: Double,
    ) {
        let room = Room(size: Size(width: 400, height: height))
        #expect(abs(room.base - room.rest.strip - strip) < 0.1)
    }

    @Test
    func `the columns stand on a whole point in every window`() {
        for height in stride(from: 600.0, through: 900, by: 3.3) {
            let room = Room(size: Size(width: 440, height: height))
            #expect(room.base == room.base.rounded())
        }
    }

    @Test
    func `the figure sets out gently while the rows go evenly with the finger`() {
        let room = Room(size: Self.sizes[4])
        let (rest, open) = (room.rest, room.open(onSite: 1))
        let first = room.heights(Pose(opening: 0.072))
        #expect(
            abs((first.month.top - rest.month.top) / (open.month.top - rest.month.top) - 0.1) < 1e-6
        )
        #expect(abs((first.figure - rest.figure) / (open.figure - rest.figure) - 0.028) < 1e-6)
        #expect(room.heights(Pose()) == rest)
        #expect(abs(room.heights(Pose(opening: 0.72)).others - open.others) < 1e-6)
    }

    @Test(arguments: sizes, 5...7)
    func `the rows end above the month, which stays there however many days have one`(
        size: Size,
        days: Int,
    ) {
        let room = Room(size: size)
        let opening = room.opening(.rows(days))
        let end = opening.middle(of: days - 1) + opening.row / 2
        #expect(abs(room.open(onSite: 1).month.top - end - 5) < 0.001)
        #expect(opening.row >= 28 && opening.block <= opening.row - 14)
    }

    @Test(arguments: [1, 1.5, 1.95, 2.5])
    func `the week opens downwards in every window that the picture fits`(text: Double) {
        let rooms = stride(from: 620.0, through: 1_600, by: 20)
            .map { Room(size: Size(width: 700, height: $0), text: text) }
        #expect(rooms.last?.fits == true)
        for room in rooms where room.fits { #expect(room.way(onSite: 0) > 100) }
    }

    @Test
    func `the rows of the open week share its height and grow with the text`() {
        let size = Size(width: 440, height: 1_000)
        let openings = [5, 6, 7].map { Room(size: size).opening(.rows($0)) }
        #expect(openings.map(\.row) == [54, 45, 270 / 7])
        #expect(openings.map(\.block) == [26, 26, 270 / 7 - 14])
        let large = Room(size: size, text: 1.5)
        #expect(large.open(onSite: 1).month.height == 90)
        #expect(large.open(onSite: 1).figureSize == 66)
        // Seven days with the least height need more than five with the usual one.
        #expect(
            large.opening(.rows(7)).row == 42
                && large.opening(.rows(5)).block == 39
        )
    }

    @Test
    func `the hours of a day keep a least width beside its name in a narrow and tall window`() {
        let size = Size(width: 320, height: 1_000)
        #expect(Room(size: size, text: 1.46).fits && !Room(size: size, text: 1.47).fits)
        #expect(Room(size: size, text: 1.46).times.length >= 96)
        #expect(Room.usual.times == 88...362)
    }

    @Test
    func `the text can grow only a little before the picture gives way to a list`() {
        let limits = Self.sizes.map { size in
            (100...400).last { Room(size: size, text: Double($0) / 100).fits } ?? 0
        }
        // In percent of the default size, for the sizes above.
        #expect(limits == [105, 101, 119, 131, 145, 154, 314])
    }
}
