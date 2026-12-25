import Testing

@testable import HoursScreen
@testable import HoursUI

@MainActor
@Suite("What is seen in the glass")
struct RunnerPainterTests {
    private static let box = Box(left: 20, top: 10, width: 60, height: 80)
    /// A line across the whole drawing.
    private static let line = Mark.Form.line(
        Mark.Line(start: Spot(left: 0, top: 50), end: Spot(left: 100, top: 50), width: 10)
    )
    private static let sheet = Mark.Form.block(
        Mark.Block(box: box, corners: Corners(upper: 0, lower: 0), outline: nil)
    )

    private func drawing(
        _ marks: [Mark],
        labels: [Mark] = [],
        months: [MonthLabel] = [],
        cursor: [Mark] = [],
        isGlass: Bool = true,
    ) -> Drawing {
        let runner = Runner(
            box: Self.box,
            rest: Self.box,
            radius: 20,
            rim: 8,
            growth: 0,
            marks: marks,
            labels: labels,
            months: months,
            cursor: cursor,
        )
        return Drawing([Mark(Self.sheet, .pane)], runner, isGlass: isGlass)
    }

    @Test
    func `the weeks end at the edge of the glass and at its round corners`() {
        let drawing = drawing([Mark(Self.line, .ink)])
        #expect(drawing.isPainted(21, 50) && drawing.isPainted(78, 50))
        #expect(!drawing.isPainted(18, 50) && !drawing.isPainted(81, 50))
        #expect(!self.drawing([Mark(Self.sheet, .ink)]).isPainted(22, 12))
    }

    @Test
    func `what the weeks leave open shows the sheet`() {
        let hole = Mark.Dot(middle: Spot(left: 50, top: 50), radius: 4, outline: nil)
        #expect(!drawing([Mark(Self.line, .ink), Mark(.dot(hole), .open)]).isPainted(50, 50))
    }

    @Test
    func `a date that the glass meets lies in front of it and goes on beyond its edge`() {
        let date = Mark(Self.line, .ink)
        let drawing = drawing([Mark(Self.line, .soft)], labels: [date])
        #expect(drawing.isPainted(5, 50) && drawing.isPainted(95, 50))
        #expect(drawing.brightness(50, 50) == Drawing([date]).brightness(50, 50))
    }

    @Test
    func `a month lies in front of the glass and also stands beside it`() {
        let name = Mark(Self.line, .ink)
        let above = Mark.Line(
            start: Spot(left: 0, top: 25),
            end: Spot(left: 100, top: 25),
            width: 9,
        )
        let month = MonthLabel(id: 0, name: name, figure: Mark(.line(above), .ink))
        let drawing = drawing([Mark(Self.line, .soft)], months: [month])
        #expect(drawing.isPainted(5, 50) && drawing.isPainted(5, 25))
        #expect(drawing.brightness(50, 50) == Drawing([name]).brightness(50, 50))
    }

    @Test
    func `the cursor lies in front and also reaches beyond the glass`() {
        let cursor = Mark(Self.line, .ink)
        let drawing = drawing([Mark(Self.line, .soft)], cursor: [cursor])
        #expect(drawing.isPainted(5, 50))
        #expect(drawing.brightness(50, 50) == Drawing([cursor]).brightness(50, 50))
    }

    @Test
    func `without glass a border lies on the weeks and below the cursor`() {
        let weeks = [Mark(Self.line, .ink)]
        let glass = drawing(weeks)
        let plain = drawing(weeks, isGlass: false)
        #expect(!glass.isPainted(20, 70) && plain.isPainted(20, 70) && plain.isPainted(50, 89))
        #expect(plain.brightness(20, 50) > glass.brightness(20, 50))
        #expect(!plain.isPainted(19, 70) && !plain.isPainted(50, 70) && !plain.isPainted(80, 70))
        let cursor = drawing([], cursor: weeks, isGlass: false)
        #expect(cursor.brightness(20, 50) == glass.brightness(50, 50))
    }
}
