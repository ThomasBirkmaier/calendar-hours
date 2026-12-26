import Testing

@testable import HoursScreen

/// The heights with the list of all other calendars open, and where they stand in it.
struct RoomListTests {
    private static let sizes = [
        Size(width: 375, height: 667), Size(width: 390, height: 640),
        Size(width: 402, height: 874), Size(width: 440, height: 860),
        Size(width: 440, height: 956), Size(width: 900, height: 1_600),
    ]

    private func pose(_ lines: Double, _ list: Double = 1) -> Pose {
        Pose().with(.list, list).with(.lines, lines)
    }

    @Test(arguments: [
        (Size(width: 375, height: 667), [48.99, 286.53, 370.53, 458.53, 477, 477]),
        (Size(width: 390, height: 640), [47.27, 278.45, 362.45, 450.45, 450.45, 450.45]),
        (Size(width: 402, height: 874), [60, 374.98, 458.98, 546.98, 634.98, 678]),
        (Size(width: 440, height: 700), [51.09, 305.75, 389.75, 477.75, 509, 509]),
        (Size(width: 440, height: 956), [60, 408.19, 492.19, 580.19, 668.19, 760]),
    ])
    func `the strip begins below the last line of the list, as the design has it`(
        size: Size,
        expected: [Double],
    ) {
        let room = Room(size: size)
        let open = room.heights(pose(1))
        #expect(open.month.top == room.rest.month.top && open.figure == room.rest.figure)
        let strips = [1.0, 3, 5, 20].map { room.heights(pose($0)).strip }
        let heights = [open.month.height, open.others] + strips
        #expect(zip(heights, expected).allSatisfy { abs($0 - $1) < 0.02 })
    }

    @Test(arguments: sizes, [1, 1.2])
    func `lines get narrower before one is left out, and the strip never gets too low`(
        size: Size,
        text: Double,
    ) {
        let room = Room(size: size, text: text)
        guard room.fits else { return }
        var last = room.heights(pose(1)).strip
        for lines in 1...30 {
            let cells = room.calendarCells(pose(Double(lines)))
            let strip = room.strip(pose(Double(lines)))
            #expect(cells.count.isMultiple(of: 2) && cells.count <= 2 * lines)
            let rows = Set(cells.map { ($0.height * 100).rounded() / 100 })
            #expect(rows.count == 1 && cells.allSatisfy { $0.height >= 34 * text - 1e-6 })
            #expect(cells.allSatisfy { $0.height <= 44 * text + 1e-6 })
            // One more line would be too narrow.
            let next = Double(cells.count / 2 + 1) * 34 * text
            #expect(cells.count == 2 * lines || room.base - 86 - cells[0].top < next)
            #expect(abs((cells.last?.bottom ?? 0) + 6 - strip.top) < 1e-6)
            #expect(strip.height >= 80 && strip.top >= last)
            last = strip.top
        }
    }

    @Test(arguments: sizes)
    func `the line of the calendars stands in the middle of its row and rises to be the header`(
        size: Size
    ) {
        let room = Room(size: size)
        for state in [Pose(), Pose(opening: 1), Pose(share: 1), Pose(settings: 1)] {
            let heights = room.heights(state)
            let middle = (heights.others + heights.strip) / 2
            #expect(abs(heights.calendars - middle - 5) < 1e-6)
        }
        for lines in [1.0, 4] {
            let open = room.heights(pose(lines))
            #expect(abs(open.calendars - open.others - 25) < 1e-6)
            #expect(open.calendars < room.calendarCells(pose(lines))[0].top)
        }
    }

    @Test
    func `two calendars stand beside one another in each line`() {
        let room = Room(size: Size(width: 440, height: 860))
        let (cells, columns) = (room.calendarCells(pose(3)), room.columns(Pose()))
        #expect(cells.count == 6)
        #expect(cells.map(\.left) == [20, 234, 20, 234, 20, 234])
        #expect(cells.allSatisfy { $0.width == 186 })
        #expect(cells[1].right == columns.right && cells[0].top == cells[1].top)
        #expect(abs(cells[0].top - room.heights(pose(3)).others - 34) < 1e-6)
        #expect(cells[2].top == cells[0].bottom)
    }

    @Test(arguments: [(375.0, 153.5), (402, 167), (440, 186)], [1, 1.2])
    func `a dot begins with its cell and takes 16 points from the name`(
        width: (screen: Double, cell: Double),
        text: Double,
    ) {
        let room = Room(size: Size(width: width.screen, height: 956), text: text)
        for cell in room.calendarCells(pose(3)) {
            let (dot, name) = (room.calendarDot(in: cell), room.calendarText(in: cell))
            #expect(cell.width == width.cell && dot.left == cell.left)
            #expect(dot.width == 8 && dot.height == 8)
            #expect(abs(dot.top + 4 - (cell.top + cell.bottom) / 2) < 1e-6)
            #expect(name.left == dot.right + 8 && name.right == cell.right)
            #expect(name.top == cell.top && name.height == cell.height)
        }
    }

    @Test(arguments: sizes)
    func `nothing leaps on the way to the list and to more lines`(size: Size) {
        let room = Room(size: size)
        #expect(room.heights(pose(4, 0)) == room.rest)
        let opening = (0...100).map { room.heights(pose(4, Double($0) / 100)) }
        let growing = (0...100).map { room.heights(pose(1 + Double($0) / 20)) }
        for way in [opening, growing] {
            for (one, next) in zip(way, way.dropFirst()) {
                #expect(abs(one.strip - next.strip) < 5 && abs(one.others - next.others) < 2)
                #expect(next.others <= next.strip)
            }
        }
        // Between two years a line that has begun has its calendars.
        #expect(room.calendarCells(pose(1.1)).count == 4)
    }
}
