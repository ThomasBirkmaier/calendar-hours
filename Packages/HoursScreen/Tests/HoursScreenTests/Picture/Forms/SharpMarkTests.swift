import Testing

@testable import HoursScreen

struct SharpMarkTests {
    private static let pixels = Pixels(density: 2)
    private static let box = Box(left: 10.2, top: 20.2, width: 30.2, height: 40.2)

    private func sharp(_ form: Mark.Form) -> Mark.Form {
        Mark(form: form, tone: .ink, opacity: 1).sharp(on: Self.pixels).form
    }

    private func block(width: Double, height: Double, outline: Double?) -> Mark.Block {
        Mark.Block(
            box: Box(left: 10, top: 20, width: width, height: height),
            corners: Corners(upper: 3.5, lower: 0),
            outline: outline,
        )
        .sharp(on: Self.pixels)
    }

    @Test
    func `a block, a frame and a fade have their edges on whole pixels`() {
        let round = Corners(upper: 4, lower: 2)
        let space = Box(left: 10, top: 20, width: 30.5, height: 40.5)
        #expect(
            sharp(.block(Mark.Block(box: Self.box, corners: round, outline: 0.667)))
                == .block(Mark.Block(box: space, corners: round, outline: 0.5))
        )
        #expect(
            sharp(.fade(Mark.Fade(box: Self.box, full: 12.3, empty: 9)))
                == .fade(Mark.Fade(box: space, full: 12.3, empty: 9))
        )
        // The sides of its line lie there and not its middle.
        let frame = Box(left: 10.25, top: 20, width: 30, height: 40.25)
        #expect(
            sharp(.frame(Mark.Frame(box: Self.box, radius: 12, width: 0.333)))
                == .frame(Mark.Frame(box: frame, radius: 12, width: 0.5))
        )
    }

    @Test
    func `a line has its sides and its ends on whole pixels, upright and level`() {
        let (start, end) = (Spot(left: 10.2, top: 20.2), Spot(left: 10.2, top: 30.4))
        let upright = Mark.Line(start: start, end: end, width: 0.333)
        #expect(
            sharp(.line(upright))
                == .line(
                    Mark.Line(
                        start: Spot(left: 10.25, top: 20),
                        end: Spot(left: 10.25, top: 30.5),
                        width: 0.5,
                    )
                )
        )
        let level = Mark.Line(start: start, end: Spot(left: 17.4, top: 20.2), width: 1)
        #expect(
            sharp(.line(level))
                == .line(
                    Mark.Line(
                        start: Spot(left: 10, top: 20),
                        end: Spot(left: 17.5, top: 20),
                        width: 1,
                    )
                )
        )
    }

    @Test
    func `a dot, a text and a form of many pieces stay where they are`() {
        let spot = Spot(left: 10.2, top: 20.2)
        #expect(
            sharp(.dot(Mark.Dot(middle: spot, radius: 3.4, outline: 1.333)))
                == .dot(Mark.Dot(middle: spot, radius: 3.4, outline: 1.5))
        )
        let label = Mark.Form.label(
            Label(texts: ["12"], Design.Label.plain, room: Self.box, .center)
        )
        let outline = Mark.Form.outline(
            Mark.Outline(points: [spot], isClosed: true, width: nil)
        )
        #expect(sharp(label) == label && sharp(outline) == outline)
    }

    @Test
    func `a block that is too small for its outline is filled`() {
        #expect(block(width: 20, height: 2.5, outline: 1).outline == 1)
        #expect(block(width: 20, height: 2, outline: 1).outline == nil)
        #expect(block(width: 1.5, height: 20, outline: 1).outline == nil)
    }

    @Test
    func `corners are never rounder than half of the shorter side`() {
        #expect(
            block(width: 20, height: 8, outline: nil).corners == Corners(upper: 3.5, lower: 0)
        )
        #expect(
            block(width: 20, height: 5, outline: nil).corners == Corners(upper: 2.5, lower: 0)
        )
        #expect(block(width: 3, height: 5, outline: nil).corners == Corners(upper: 1.5, lower: 0))
    }
}
