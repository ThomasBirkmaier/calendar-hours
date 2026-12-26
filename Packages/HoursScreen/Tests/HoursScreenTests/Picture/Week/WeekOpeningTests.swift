import Testing

@testable import HoursScreen

struct WeekOpeningTests {
    /// A part of a day: where it lies in the line of the week and where its times of day are.
    private struct Block {
        let day: Int
        let line: ClosedRange<Double>
        let times: ClosedRange<Double>

        /// Returns the space of the block after a part of the way.
        func box(_ opening: WeekOpening, after part: Double) -> Box {
            let position = opening.position(of: day, after: part)
            let left = line.lowerBound.mixed(with: times.lowerBound, position.sideways)
            let right = line.upperBound.mixed(with: times.upperBound, position.sideways)
            let height = opening.block(of: day)
            let top = position.level - height / 2
            return Box(left: left, top: top, width: right - left, height: height)
        }
    }

    /// Creates the way of a week whose first row lies at its line.
    private static func opening(
        _ days: [Double],
        row: Double = 44,
        clear: Double = 25,
    ) -> WeekOpening {
        WeekOpening(line: 150, top: 118, row: row, days: days, block: clear - 3, clear: clear)
    }

    /// Makes up the blocks of 5 to 7 days, each with 1 to 4 of them between 5:00 and 23:00.
    private func blocks(of days: Int, _ dice: inout Dice) -> [Block] {
        var end = 20.0
        return (0..<days)
            .flatMap { day in
                let count = 2 * Int.random(in: 1...4, using: &dice)
                let times = (0..<count).map { _ in Double.random(in: 5...23, using: &dice) }
                    .sorted()
                return stride(from: 0, to: count, by: 2)
                    .map { index in
                        let (from, until) = (times[index], times[index + 1])
                        let line = end...(end + (until - from) * 7)
                        end = line.upperBound
                        return Block(
                            day: day,
                            line: line,
                            times: (13 + from * 15)...(13 + until * 15),
                        )
                    }
            }
    }

    @Test(arguments: 0..<60)
    func `two days never share a place on the way`(seed: Int) {
        var dice = Dice(seed + 1)
        let days = Int.random(in: 5...7, using: &dice)
        let blocks = blocks(of: days, &dice)
        let size = Size(width: 440, height: Double.random(in: 640...1_000, using: &dice))
        let large = Room(size: size, text: Double.random(in: 0.8...1.5, using: &dice))
        // With text that is too large the screen is a list, in which nothing comes loose.
        let opening = (large.fits ? large : Room(size: size))
            .opening(.rows(days))
        for step in 0...100 {
            let boxes = blocks.map { block in
                (day: block.day, box: block.box(opening, after: Double(step) / 100))
            }
            let isShared = boxes.enumerated()
                .contains { index, one in
                    boxes.dropFirst(index + 1)
                        .contains { $0.day != one.day && one.box.overlap(with: $0.box) >= 0.01 }
                }
            #expect(!isShared, "after \(step) %")
        }
    }

    /// The heights and sizes of text are those in which the days come closest to each other.
    @Test(arguments: [(675, 1), (800, 1.15), (850, 1.3), (980, 1.55)], 5...7)
    func `a day goes sideways only when it is clear of the day below it`(
        screen: (height: Double, text: Double),
        count: Int,
    ) {
        let room = Room(size: Size(width: 440, height: screen.height), text: screen.text)
        let opening = room.opening(.rows(count))
        for step in 0...200 {
            let days = (0..<count).map { opening.position(of: $0, after: Double(step) / 200) }
            for (day, below) in zip(days, days.dropFirst())
            where max(day.sideways, below.sideways) > 0 {
                #expect(below.level - day.level - opening.block > 2.999)
            }
        }
    }

    @Test
    func `a first day whose row lies at the line goes there late and spreads last`() {
        let opening = Self.opening(.rows(5))
        let days = [0.3, 0.56, 0.6, 0.74, 0.8].map { opening.position(of: 0, after: $0) }
        #expect(days[1].level == 150 && days[2].level < 150)
        #expect(days[3].sideways == 0 && days[4].sideways > 0)
        // By then the next day has left the line.
        #expect(opening.position(of: 1, after: 0.74).level > 150 + opening.block)
    }

    /// With small text a block is lower than half a row, in which a day of no height would stand.
    @Test(
        arguments: [[Double].rows(5), .rows(6), .rows(7), .rows(5, 0.3, 0.3), .rows(5, 0, 0.8)],
        [25.0, 17],
    )
    func `the days start in the line and end in their rows`(days: [Double], clear: Double) {
        let opening = Self.opening(days, clear: clear)
        for index in days.indices {
            let first = opening.position(of: index, after: 0)
            let last = opening.position(of: index, after: 1)
            #expect(first.level == 150 && first.sideways == 0)
            #expect(abs(last.level - opening.middle(of: index)) < 0.001 && last.sideways == 1)
        }
    }

    /// Seven rows can be lower than what keeps two days on the way clear of each other.
    @Test(arguments: [[Double].rows(7), .rows(5, 0.3, 0.3)])
    func `the days also end in rows that are low`(days: [Double]) {
        let opening = Self.opening(days, row: 22)
        for index in days.indices {
            let last = opening.position(of: index, after: 1)
            #expect(abs(last.level - opening.middle(of: index)) < 0.001 && last.sideways == 1)
        }
    }

    @Test(arguments: [[Double].rows(5), .rows(7), .rows(5, 0.3, 0.3)])
    func `a day goes sideways once it has come loose from the line`(days: [Double]) {
        let opening = Self.opening(days)
        for index in days.indices {
            #expect(opening.position(of: index, after: 0).loose == 0)
            for step in 0...200 {
                let position = opening.position(of: index, after: Double(step) / 200)
                #expect(position.sideways == 0 || position.loose > 0.999)
                #expect(position.loose < 1 || position.level != opening.line)
            }
        }
    }

    @Test
    func `the last day stays under the finger until the rows are down`() {
        let opening = Self.opening(.rows(5))
        let way = opening.middle(of: 4) - 150
        for step in 0...72 {
            let part = Double(step) / 100
            #expect(
                abs(opening.position(of: 4, after: part).level - (150 + way * part / 0.72)) < 0.001
            )
        }
    }

    @Test
    func `nothing jumps while a day at the weekend gets its row`() {
        let size = Size(width: 440, height: 700)
        for part in stride(from: 0.0, through: 1, by: 0.1) {
            let positions = (0...100)
                .map { step in
                    let opening = Room(size: size)
                        .opening(.rows(5, Double(step) / 100, 0))
                    return (0..<7).map { opening.position(of: $0, after: part) }
                }
            for (before, after) in zip(positions, positions.dropFirst()) {
                for (one, other) in zip(before, after) {
                    #expect(abs(one.level - other.level) < 2)
                    #expect(abs(one.sideways - other.sideways) < 0.15)
                }
            }
        }
    }
}
