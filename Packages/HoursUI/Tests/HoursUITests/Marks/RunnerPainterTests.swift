import Testing

@testable import HoursScreen
@testable import HoursUI

@MainActor
@Suite("What is seen in the glass")
struct RunnerPainterTests {
    private static let box = Box(left: 20, top: 10, width: 60, height: 80)
    /// A line across the whole drawing.
    private static let line = Mark.Form.line(
        Spot(left: 0, top: 50),
        Spot(left: 100, top: 50),
        width: 10,
    )

    private func drawing(_ marks: [Mark], labels: [Mark] = [], cursor: [Mark] = []) -> Drawing {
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
            [Mark(.block(Self.box, Corners(upper: 0, lower: 0), outline: nil), .pane)],
            runner,
        )
    }

    @Test
    func `the weeks end at the edge of the glass and at its round corners`() {
        let drawing = drawing([Mark(Self.line, .ink)])
        #expect(drawing.isPainted(21, 50) && drawing.isPainted(78, 50))
        #expect(!drawing.isPainted(18, 50) && !drawing.isPainted(81, 50))
        let full = Mark(.block(Self.box, Corners(upper: 0, lower: 0), outline: nil), .ink)
        #expect(!self.drawing([full]).isPainted(22, 12))
    }

    @Test
    func `what the weeks leave open shows the sheet`() {
        let hole = Mark(.dot(Spot(left: 50, top: 50), radius: 4, outline: nil), .open)
        #expect(!drawing([Mark(Self.line, .ink), hole]).isPainted(50, 50))
    }

    @Test
    func `the dates end earlier than the weeks`() {
        let drawing = drawing([], labels: [Mark(Self.line, .ink)])
        #expect(drawing.isPainted(31, 50) && drawing.isPainted(68, 50))
        #expect(!drawing.isPainted(28, 50) && !drawing.isPainted(71, 50))
    }

    @Test
    func `the cursor lies in front and also reaches beyond the glass`() {
        let cursor = Mark(Self.line, .ink)
        let drawing = drawing([Mark(Self.line, .soft)], cursor: [cursor])
        #expect(drawing.isPainted(5, 50))
        #expect(drawing.brightness(50, 50) == Drawing([cursor]).brightness(50, 50))
    }
}
