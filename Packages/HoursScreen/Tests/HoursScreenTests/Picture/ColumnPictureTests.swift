import Foundation
import HoursCore
import Testing

@testable import HoursScreen

struct ColumnPictureTests {
    private static let frame = CGRect(x: 0, y: 350, width: 440, height: 220)

    /// Draws a week with its middle at 220, at the width of a week or of a week in a quarter.
    private func marks(_ column: WeekColumn, share: Double, zoom: Double = 0) -> [Mark] {
        // An hour is 3.7 points high.
        let hours = 196 / 3.7
        let pose = Pose(
            week: 26,
            zoom: zoom,
            share: share,
            hours: hours,
            firstWeek: 0,
            lastWeek: 52,
        )
        let scale = StripScale(pose, in: Self.frame)
        return ColumnPicture(column: column, number: 26, scale: scale).marks()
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
                #expect(above.maxY <= below.minY + 0.001)
            }
        }
    }

    @Test
    func `a column stands on its line, days on site first, with the target above the hours`() {
        let column = WeekColumn.of([
            (8, .home), (9, .onSite), (0, .off), (7, .onSite), (0, .open), (2, nil), (0, nil),
        ])
        let marks = marks(column, share: 0)
        let days = marks.prefix(4).sorted { ($0.block?.maxY ?? 0) > ($1.block?.maxY ?? 0) }
        let blocks = days.compactMap(\.block)
        // Half of a gap goes off on each side where another day is.
        let hours = zip(blocks, [1.25, 2.5, 2.5, 1.25]).map { Double($0.height + $1) / 3.7 }
        #expect(hours.map { ($0 * 10).rounded() / 10 } == [7, 9, 2, 8])
        #expect(blocks.allSatisfy { abs($0.midX - 220) < 1e-6 && abs($0.width - 42) < 1e-6 })
        #expect(days.map(\.isOnSite) == [true, true, false, false])
        let target = marks.flatMap(\.line)
        let level = 570 - 36 * 3.7
        #expect(target.map { $0.x.rounded() } == [192, 248] && target.map(\.y) == [level, level])
        #expect(marks.last?.opacity == 1)
    }

    @Test
    func `a day at home is only outlined and has its own tone, and nothing else is seen`() {
        let column = WeekColumn.of(
            [(8, .onSite), (8, .home), (0, .off), (0, .open)],
            target: nil,
        )
        for (share, radius) in [(0.0, 4.0), (1, 9)] {
            let blocks = marks(column, share: share).prefix(2)
            #expect(blocks.map(\.tone) == [.site, .home].reversed())
            for mark in blocks {
                let box = mark.block ?? .zero
                #expect(mark.form == .block(box, radius: radius, isFilled: mark.tone == .site))
            }
        }
        #expect(marks(column, share: 0).filter { $0.opacity > 0 }.count == 2)
    }

    @Test
    func `in the grid each weekday has its row, a day off is a dot and the weekend is gone`() {
        let column = WeekColumn.of([
            (8, .home), (9, .onSite), (3, .off), (0, .notRecorded), (0, .open), (2, nil), (0, nil),
        ])
        let seen = marks(column, share: 1).filter { $0.opacity > 0 }
        #expect(seen.compactMap(\.block?.midY).map { $0.rounded() } == [423, 381])
        #expect(seen.compactMap(\.dot?.y) == [465, 507, 549])
        let sizes = seen.compactMap { mark -> Double? in
            if case .dot(_, let radius) = mark.form { radius } else { nil }
        }
        #expect(sizes == [3.5, 1.1, 1.1])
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
        #expect(opacities.map { ($0[0] * 100).rounded() / 100 } == [1, 0.5, 0.02, 0.02, 1])
        let tops = [0.49, 0.51].map { marks(column, share: $0)[0].block?.minY ?? 0 }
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
        let feet = blocks.dropFirst(passing).compactMap(\.block?.maxY)
        #expect(zip(feet, feet.dropFirst()).allSatisfy { $0 > $1 })
    }

    @Test(arguments: [0.0, 1, 2])
    func `a column is as high as its hours, and no day in it vanishes`(
        zoom: Double
    ) {
        for days in [[0.5], [0.1, 0.1, 0.1], [8, 0.25, 8], [0.25, 8, 0.5, 8, 0.1]] {
            let column = WeekColumn.of(days.map { ($0, .home) }, target: nil)
            let blocks = marks(column, share: 0, zoom: zoom).compactMap(\.block)
            #expect(blocks.count == days.count)
            #expect(blocks.first?.maxY == 570)
            #expect(abs((blocks.last?.minY ?? 0) - 570 + column.hours * 3.7) < 1e-6)
            for (block, hours) in zip(blocks, days.reversed()) {
                #expect(block.height >= min(hours * 3.7, 1) - 1e-6)
            }
            for (below, above) in zip(blocks, blocks.dropFirst()) {
                #expect(above.maxY <= below.minY + 1e-6)
            }
        }
    }

    @Test
    func `the days of a narrow week are finer but never vanish`() {
        let column = WeekColumn.of([(8, .onSite)])
        for share in [0.0, 1] {
            let block = marks(column, share: share, zoom: 2)[0].block ?? .zero
            #expect(block.width > 5 && block.width < 400 / 53 && block.height > 20)
        }
    }
}

extension Mark {
    /// Whether the mark is that of a day on site, filled and in its own tone.
    var isOnSite: Bool {
        if case .block(_, _, true) = form { tone == .site } else { false }
    }
}
