import HoursCore
import Testing

@testable import HoursScreen

/// The places of the texts in the rows of the opened week.
struct DayPlaceTests {
    private var scenario = Scenario()
    private let monday = Day(12, 10, 2_026)

    init() {
        scenario.addOrdinaryDays(monday...monday.advanced(by: 4))
    }

    @Test
    func `each row has its weekday, its date and its hours on one line`() {
        let rows = scenario.drawing(opening: 1).rows
        #expect(rows.count == 5)
        for row in rows {
            let texts = [row.weekday, row.number, row.hours]
            #expect(texts.map(\.spot.left) == [20, 76, 420])
            #expect(texts.map(\.side) == [.leading, .trailing, .trailing])
            #expect(Set(texts.map(\.spot.top)).count == 1 && texts.allSatisfy { $0.opacity == 1 })
            #expect(abs(texts[0].spot.top - row.box.level - 5.325) < 0.001)
            #expect(row.box.left == 8 && row.box.width == 424)
        }
        for (row, below) in zip(rows, rows.dropFirst()) {
            #expect(abs(row.box.bottom - below.box.top) < 0.001)
        }
    }

    @Test
    func `a row says how high its blocks are`() {
        let drawing = scenario.drawing(opening: 1)
        for row in drawing.rows {
            let blocks = drawing.blocks.filter { abs($0.level - row.box.level) < 1 }
            #expect(!blocks.isEmpty)
            #expect(blocks.allSatisfy { abs($0.height - row.block) < 0.001 })
            #expect(row.block < row.box.height)
        }
    }

    @Test
    func `the date of today is red, and both of its texts are bolder`() {
        let rows = scenario.drawing(opening: 1).rows
        #expect(rows.map(\.number.tone) == [.soft, .soft, .now, .soft, .soft])
        #expect(rows[2].weekday.style.weight == .bold && rows[1].weekday.style.weight == .medium)
        #expect(rows[2].number.style.weight == .semibold)
    }

    @Test
    mutating func `a day without hours has a pale line in their place`() {
        scenario.events = []
        #expect(
            scenario.drawing(opening: 1).rows.map(\.hours.tone)
                == Array(repeating: .soft, count: 5)
        )
    }

    @Test
    func `as long as the week is a line there are no rows`() {
        #expect(scenario.drawing(opening: 0).rows.isEmpty)
        #expect(scenario.drawing(opening: 0.01).rows.allSatisfy { $0.hours.opacity == 0 })
    }

    @Test
    func `the texts of a row come together, after its blocks have left their place`() {
        let picture = scenario.weekPicture()
        for step in 0...100 {
            let pose = Pose.resting().with(.opening, Double(step) / 100)
            let drawing = picture.drawing(pose, in: .usual, nil, width: Ruler.width(of:_:))
            for row in drawing.rows {
                #expect(row.weekday.opacity == row.hours.opacity)
                guard row.weekday.opacity > 0 else { continue }
                let lefts = drawing.blocks.filter { abs($0.level - row.box.level) < 1 }.map(\.left)
                #expect((lefts.min() ?? 0) >= 76)
            }
            // Now has only one colour, so the date of today is there or not.
            #expect(
                [0, 1].contains(drawing.rows.first { $0.number.tone == .now }?.number.opacity ?? 0)
            )
        }
    }

    @Test
    mutating func `they wait until the dot of a day off has left their place as well`() throws {
        // A target this low puts the first dots of a week off below the names of the days.
        try scenario.setTarget(10)
        scenario.events = []
        scenario.addAllDay("Hiking", on: monday...monday.advanced(by: 4))
        let picture = scenario.weekPicture()
        for step in 0...100 {
            let pose = Pose.resting().with(.opening, Double(step) / 100)
            let drawing = picture.drawing(pose, in: .usual, nil, width: Ruler.width(of:_:))
            for (row, dot) in zip(drawing.rows, drawing.marks.compactMap(\.dot))
            where row.weekday.opacity > 0 {
                #expect(dot.left - 3.5 > 76)
            }
        }
        #expect(scenario.drawing(opening: 1).rows.allSatisfy { $0.weekday.opacity == 1 })
    }

    @Test
    func `the texts grow with those of the device`() {
        let room = Room(size: Size(width: 440, height: 1_000), text: 1.3)
        let row = scenario.drawing(opening: 1, in: room).rows.first
        #expect(row?.weekday.style.size == 19.5 && row?.hours.style.size == 17 * 1.3)
        #expect(row?.number.spot.left == 20 + 56 * 1.3)
    }
}
