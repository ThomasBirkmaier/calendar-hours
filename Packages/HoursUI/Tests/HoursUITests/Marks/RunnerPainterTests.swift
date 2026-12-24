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
        names: [Mark] = [],
        cursor: [Mark] = [],
        isGlass: Bool = true,
    ) -> Drawing {
        let runner = Runner(
            box: Self.box,
            rest: Self.box,
            radius: 20,
            marks: marks,
            labels: labels,
            labelBox: Self.box.grown(by: -10, atEnds: 0),
            cursor: cursor,
        )
        return Drawing(
            [Mark(Self.sheet, .pane)],
            runner,
            names: names,
            isGlass: isGlass,
        )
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
    func `the dates end earlier than the weeks`() {
        let drawing = drawing([], labels: [Mark(Self.line, .ink)])
        #expect(drawing.isPainted(31, 50) && drawing.isPainted(68, 50))
        #expect(!drawing.isPainted(28, 50) && !drawing.isPainted(71, 50))
    }

    @Test
    func `a name of a month lies in front of the sheet and ends at the glass`() {
        let name = [Mark(Self.line, .ink)]
        #expect(drawing([]).brightness(50, 50) == 255)
        for isGlass in [true, false] {
            let drawing = drawing([], names: name, isGlass: isGlass)
            #expect(drawing.isPainted(21, 50) && drawing.isPainted(78, 50))
            #expect(!drawing.isPainted(18, 50) && !drawing.isPainted(81, 50))
        }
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
