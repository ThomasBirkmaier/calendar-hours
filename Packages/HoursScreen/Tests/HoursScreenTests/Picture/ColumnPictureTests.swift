import HoursCore
import Testing

@testable import HoursScreen

struct ColumnPictureTests {
    private static let frame = Box(left: 0, top: 350, width: 440, height: 220)

    /// Draws a week with its middle at 220, at the width of a week or of a week in a quarter.
    private func marks(_ column: WeekColumn, share: Double, zoom: Double = 0) -> [Mark] {
        // An hour is 3.7 points high.
        var pose = Pose(week: 26, zoom: zoom, share: share, hours: 202 / 3.7 - 2.4)
        pose.lastWeek = 52
        let scale = StripScale(
            pose,
            telling: Weeks.thursday(of: 26),
            in: Self.frame,
            on: .sharpest,
        )
        return ColumnPicture(
            column: column,
            number: 26,
            scale: scale,
            nearness: Nearness(pose, isOnGlass: true),
        )
        .marks()
    }

    @Test(arguments: 0..<60)
    func `days that turn into the grid never cross`(seed: Int) {
        let column = WeekColumn.invented(seed)
        for step in 0...50 {
            let marks = marks(column, share: Double(step) / 50, zoom: Double(seed % 2))
            // Those that pass others come first.
            let days = column.stack.filter { !column.passes($0) }
            let blocks = zip(days, marks.dropFirst(column.stack.count - days.count))
                .filter { entry, _ in [.onSite, .home].contains(entry.kind) }
                .compactMap(\.1.block)
            for (below, above) in zip(blocks, blocks.dropFirst()) {
                #expect(above.bottom <= below.top + 0.001)
            }
        }
    }

    @Test
    func `a column stands on its line, days on site first`() {
        let column = WeekColumn.of([
            (8, .home), (9, .onSite), (0, .off), (7, .onSite), (0, .open), (2, nil), (0, nil),
        ])
        let marks = marks(column, share: 0)
        let days = marks.prefix(4).sorted { ($0.block?.bottom ?? 0) > ($1.block?.bottom ?? 0) }
        let blocks = days.compactMap(\.block)
        // Half of a gap goes off on each side where another day is.
        let hours = zip(blocks, [1.25, 2.5, 2.5, 1.25]).map { ($0.height + $1) / 3.7 }
        #expect(hours.map { ($0 * 10).rounded() / 10 } == [7, 9, 2, 8])
        #expect(blocks.allSatisfy { abs($0.middle - 220) < 1e-6 && abs($0.width - 42) < 1e-6 })
        #expect(days.map(\.isOnSite) == [true, true, false, false])
    }

    @Test
    func `a day at home is only outlined and has its own tone, and nothing else is seen`() {
        let column = WeekColumn.of(
            [(8, .onSite), (8, .home), (0, .off), (0, .open)],
            target: nil,
        )
        for share in [0.0, 1] {
            let blocks = marks(column, share: share).prefix(2)
            #expect(blocks.map(\.tone) == [.site, .home].reversed())
            #expect(blocks.map(\.outline) == [nil, 1].reversed())
        }
        #expect(marks(column, share: 0).filter { $0.opacity > 0 }.count == 2)
    }

    @Test
    func `a day on site without hours is seen only in the grid and comes there without a jump`() {
        let column = WeekColumn.of([(8, .home), (0, .onSite), (8, .home)])
        func opacity(_ share: Double) -> Double {
            let row = Self.frame.bottom - 3.5 * 42
            let commute = marks(column, share: share)
                .first { abs(($0.block?.level ?? 0) - row) < 1 && $0.tone == .site }
            return commute?.opacity ?? 0
        }
        #expect(marks(column, share: 0).filter { $0.opacity > 0 }.count == 2)
        #expect(opacity(1) == 1 && opacity(0.45) == 0 && opacity(0.5) == 0)
        let steps = (0...100).map { opacity(Double($0) / 100) }
        #expect(zip(steps, steps.dropFirst()).allSatisfy { abs($0 - $1) < 0.04 })
    }

    @Test
    func `in the grid each weekday has its row, a day off is a dot and the weekend is gone`() {
        let column = WeekColumn.of([
            (8, .home), (9, .onSite), (3, .off), (0, .notRecorded), (0, .open), (2, nil), (0, nil),
        ])
        let seen = marks(column, share: 1).filter { $0.opacity > 0 }
        #expect(seen.compactMap(\.block?.level).map { $0.rounded() } == [423, 381])
        #expect(seen.compactMap(\.dot?.top) == [465, 507, 549])
        #expect(seen.compactMap(\.radius) == [3.5, 1, 1])
        #expect(seen.count == 5)
    }

    @Test
    func `a day at home that would pass a day on site fades over`() {
        let column = WeekColumn.of([(8, .onSite), (8, .home), (8, .onSite)], target: nil)
        let opacities = [0, 0.25, 0.49, 0.51, 1]
            .map { share in
                marks(column, share: share).compactMap { $0.block == nil ? nil : $0.opacity }
            }
        #expect(opacities.allSatisfy { $0.dropFirst() == [1, 1] })
        #expect(opacities.map { ($0[0] * 100).rounded() / 100 } == [1, 0.35, 0, 0, 1])
        let tops = [0.49, 0.51].map { marks(column, share: $0)[0].block?.top ?? 0 }
        #expect(tops[0] < 500 && tops[1] < tops[0])
        #expect(marks(column, share: 0).count == 3)
    }

    @Test(arguments: 0..<20)
    func `a push beyond either end of the way into the grid changes nothing`(seed: Int) {
        let column = WeekColumn.invented(seed)
        #expect(marks(column, share: 1.01) == marks(column, share: 1))
        #expect(marks(column, share: -0.01) == marks(column, share: 0))
    }

    @Test(arguments: 0..<60)
    func `what passes a day on site lies behind it`(seed: Int) {
        let column = WeekColumn.invented(seed)
        let passing = column.stack.count(where: column.passes)
        let blocks = marks(column, share: 0.3).filter { $0.block != nil }
        #expect(blocks.count == column.stack.count)
        #expect(blocks.prefix(passing).allSatisfy { !$0.isOnSite })
        #expect(
            blocks.dropFirst(passing).count(where: \.isOnSite) == blocks.count(where: \.isOnSite)
        )
        // The days after them lie as they are stacked, from the foot to the top.
        let feet = blocks.dropFirst(passing).compactMap(\.block?.bottom)
        #expect(zip(feet, feet.dropFirst()).allSatisfy { $0 > $1 })
    }

    @Test(arguments: [0.0, 1, 5])
    func `a column is as high as its hours, and no day in it vanishes`(zoom: Double) {
        for days in [[0.5], [0.1, 0.1, 0.1], [8, 0.25, 8], [0.25, 8, 0.5, 8, 0.1]] {
            let column = WeekColumn.of(days.map { ($0, .home) }, target: nil)
            let blocks = marks(column, share: 0, zoom: zoom).compactMap(\.block)
            #expect(blocks.count == (zoom < 5 ? days.count : 1))
            #expect(blocks.first?.bottom == 570)
            #expect(abs((blocks.last?.top ?? 0) - 570 + column.hours * 3.7) < 1e-6)
            guard zoom < 5 else { continue }
            for (block, hours) in zip(blocks, days.reversed()) {
                #expect(block.height >= min(hours * 3.7, 1) - 1e-6)
            }
            for (below, above) in zip(blocks, blocks.dropFirst()) {
                #expect(above.bottom <= below.top + 1e-6)
            }
        }
    }

    @Test
    func `a column has square corners on its line, which grow round on the way into the grid`() {
        let column = WeekColumn.of([(8, .onSite), (8, .onSite)], target: nil)
        let corners = [0, 0.5, 1].map { marks(column, share: $0).compactMap(\.corners) }
        #expect(corners[0] == [Corners(upper: 3.5, lower: 0), Corners(upper: 3.5, lower: 3.5)])
        #expect(corners[1][0] == Corners(upper: 6.25, lower: 4.5))
        #expect(corners[2] == [Corners(upper: 9, lower: 9), Corners(upper: 9, lower: 9)])
    }

    @Test
    func `the days of a narrow week are finer but never vanish`() {
        let column = WeekColumn.of([(8, .onSite), (8, .home)], target: nil)
        let blocks = marks(column, share: 1, zoom: 5)
        #expect(blocks.compactMap(\.outline).map { ($0 * 3).rounded() } == [2])
        #expect(blocks.compactMap(\.block?.width).allSatisfy { $0 > 5 && $0 < 400 / 53 })
        // At home a day is only a low outline there, so that the days on site stand out.
        #expect(blocks.compactMap(\.block?.height).map { $0.rounded() } == [14, 34])
        #expect(marks(column, share: 1).compactMap(\.block?.height) == [34, 34])
        // Their corners take a third of the narrow width.
        for block in blocks.filter({ $0.block != nil }) {
            #expect(block.corners?.upper == (block.block?.width ?? 0) * 0.333)
        }
    }

    @Test
    func `in a year the days of a week melt into one bar of the same height`() {
        let column = WeekColumn.of([
            (8, .home), (9, .onSite), (0, .off), (7, .onSite), (1, nil),
        ])
        let bar = marks(column, share: 0, zoom: 5)
        #expect(bar.map(\.tone) == [.site, .home] && bar.allSatisfy { $0.opacity == 1 })
        #expect(
            bar.compactMap(\.corners) == [
                Corners(upper: 1, lower: 0), Corners(upper: 1, lower: 1),
            ]
        )
        let boxes = bar.compactMap(\.block)
        #expect(abs(boxes[0].height - 16 * 3.7) < 1e-6 && boxes[0].bottom == 570)
        #expect(abs(boxes[1].top - 570 + 25 * 3.7) < 1e-6)
        #expect(abs(boxes[0].top - boxes[1].bottom - 1) < 1e-6)
        // A week is 7.55 points wide there and leaves 2 free, which is nearest to 17 pixels.
        #expect(boxes.allSatisfy { $0.width * 3 == 17 })
        // On the way both are seen in part, and a week without days on site has one block.
        let half = marks(column, share: 0, zoom: 3).map(\.opacity).filter { $0 > 0 }
        #expect(half.count == 6 && half.allSatisfy { $0 == 0.5 })
        let home = marks(.of([(8, .home)]), share: 0, zoom: 5)
        #expect(home.compactMap(\.corners) == [Corners(upper: 1, lower: 0)])
        // The bars are gone before the days have found their places in the grid.
        #expect(marks(column, share: 0.5, zoom: 5).count == column.days.count)
    }
}

extension Mark {
    /// Whether the mark is that of a day on site, filled and in its own tone.
    var isOnSite: Bool {
        block != nil && outline == nil && tone == .site
    }
}
