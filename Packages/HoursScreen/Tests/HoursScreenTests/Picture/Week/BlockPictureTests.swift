import Testing

@testable import HoursScreen

struct BlockPictureTests {
    private let box = Box(left: 10, top: 20, width: 40, height: 22)

    private func picture(
        _ left: BlockPicture.End = .free,
        _ right: BlockPicture.End = .free,
    ) -> BlockPicture {
        BlockPicture(box: box, left: left, right: right, radius: 5, outline: 1, tone: .site)
    }

    @Test
    func `on site it is filled, and nothing of an outline is drawn`() {
        let marks = picture().marks(filled: 1, seen: 1)
        #expect(marks.map(\.tone) == [.site] && marks.first?.block == box)
        #expect(marks.first?.outline == nil && marks.first?.corners == Corners(upper: 5, lower: 5))
    }

    @Test
    func `at home it is an outline through which nothing is seen`() {
        let marks = picture().marks(filled: 0, seen: 1).filter(\.isSeen)
        #expect(marks.map(\.tone) == [.open, .home] && marks.allSatisfy { $0.block == box })
        #expect(marks.last?.outline == 1)
    }

    @Test
    func `between both it gets filled inside its outline`() {
        let marks = picture().marks(filled: 0.5, seen: 1)
        #expect(marks.last?.tone == .site && marks.last?.opacity == 0.5)
        #expect(marks.contains { $0.outline == 1 })
    }

    @Test
    func `one that comes covers what is behind it before it is whole`() {
        for filled in [0.0, 0.5, 1] {
            let marks = picture().marks(filled: filled, seen: 0.25)
            #expect(marks.first?.tone == .open && marks.first?.opacity == 1)
            #expect(marks.dropFirst().filter { $0.tone != .open }.allSatisfy { $0.opacity <= 0.25 })
        }
    }

    @Test
    func `a side at which the next block begins has neither corners nor a wall of its own`() {
        let near = BlockPicture.End(round: 0, wall: 0)
        let marks = picture(.free, near).marks(filled: 0, seen: 1).filter(\.isSeen)
        #expect(marks.map(\.tone) == [.open, .home, .open])
        // What is free inside of the outline goes up to the next block.
        #expect(marks[2].space == Box(left: 11, top: 21, width: 39, height: 20))
        #expect(marks[1].points.contains(Spot(left: 50, top: 20)))
        #expect(!marks[1].points.contains(Spot(left: 10, top: 20)))
    }

    @Test
    func `one that is smaller than its outline is full`() {
        let small = BlockPicture(
            box: Box(left: 0, top: 0, width: 1, height: 22),
            left: .free,
            right: BlockPicture.End(round: 0.5, wall: 0.5),
            radius: 5,
            outline: 1,
            tone: .site,
        )
        #expect(small.marks(filled: 0, seen: 1).filter(\.isSeen).map(\.tone) == [.open, .home])
    }

    @Test(arguments: [0.0, 1])
    func `between two short breaks its corners are as round as the breaks let them`(
        filled: Double
    ) {
        let near = BlockPicture.End(round: 0.5, wall: 1)
        let marks = picture(near, near).marks(filled: filled, seen: 1)
        let points = marks.first { $0.tone != .open && $0.isSeen }?.points ?? []
        for left in [12.5, 47.5] {
            #expect(points.contains { abs($0.left - left) < 0.001 && abs($0.top - 20) < 0.001 })
        }
    }

    @Test
    func `the first piece of a day keeps as much of its corners as its width allows`() {
        let near = BlockPicture.End(round: 0, wall: 0)
        let piece = BlockPicture(
            box: Box(left: 10, top: 20, width: 3, height: 22),
            left: .free,
            right: near,
            radius: 4,
            outline: 1,
            tone: .site,
        )
        let points = piece.marks(filled: 1, seen: 1).last?.points ?? []
        #expect(points.contains { abs($0.left - 10) < 0.001 && abs($0.top - 23) < 0.001 })
        #expect(points.contains(Spot(left: 13, top: 20)))
    }
}
