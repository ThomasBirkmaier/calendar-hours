import Testing

@testable import HoursScreen
@testable import HoursUI

@MainActor
@Suite("Marks on the canvas")
struct MarkPainterTests {
    private static let box = Box(left: 20, top: 30, width: 40, height: 20)
    private static let round = Corners(upper: 4, lower: 4)
    private static let text = TextStyle(size: 13, weight: .medium)
    private static let filled = Mark.Form.block(
        Mark.Block(box: box, corners: round, outline: nil)
    )

    @Test
    func `a filled block fills its box and nothing else`() {
        let drawing = Drawing([Mark(Self.filled, .site)])
        #expect(drawing.isPainted(40, 40))
        #expect(drawing.isPainted(20, 40) && drawing.isPainted(59, 40))
        #expect(!drawing.isPainted(19, 40) && !drawing.isPainted(60, 40))
        #expect(!drawing.isPainted(20, 30))
    }

    @Test
    func `an outline lies inside of its box`() {
        let block = Mark.Block(box: Self.box, corners: Self.round, outline: 1)
        let drawing = Drawing([Mark(.block(block), .site)])
        #expect(!drawing.isPainted(40, 40))
        #expect(drawing.isPainted(20, 40) && drawing.isPainted(59, 40))
        #expect(!drawing.isPainted(19, 40) && !drawing.isPainted(60, 40))
    }

    @Test
    func `a mark is as strong as its opacity`() {
        let shades = [1, 0.5, 0]
            .map { opacity in
                Drawing([Mark(form: Self.filled, tone: .ink, opacity: opacity)]).brightness(40, 40)
            }
        #expect(shades[0] < shades[1] && shades[1] < shades[2])
        #expect(shades[2] == 255)
    }

    @Test
    func `the last mark lies in front`() {
        let ink = Mark(Self.filled, .ink)
        let soft = Mark(Self.filled, .soft)
        #expect(Drawing([ink]).brightness(40, 40) < Drawing([soft]).brightness(40, 40))
        #expect(Drawing([ink, soft]).brightness(40, 40) == Drawing([soft]).brightness(40, 40))
        #expect(Drawing([soft, ink]).brightness(40, 40) == Drawing([ink]).brightness(40, 40))
    }

    @Test
    func `a dot and a line lie where the picture puts them`() {
        let dot = Mark.Dot(middle: Spot(left: 50, top: 20), radius: 3, outline: nil)
        let line = Mark.Line(
            start: Spot(left: 10, top: 80),
            end: Spot(left: 90, top: 80),
            width: 2,
        )
        let drawing = Drawing([Mark(.dot(dot), .now), Mark(.line(line), .ink)])
        #expect(drawing.isPainted(50, 20) && !drawing.isPainted(50, 25))
        #expect(drawing.isPainted(50, 80) && !drawing.isPainted(50, 83))
        #expect(!drawing.isPainted(5, 80) && !drawing.isPainted(95, 80))
    }

    @Test
    func `a ring is open in its middle`() {
        let ring = Mark.Dot(middle: Spot(left: 50, top: 20), radius: 8, outline: 2)
        let drawing = Drawing([Mark(.dot(ring), .ink)])
        #expect(!drawing.isPainted(50, 20))
        #expect(drawing.isPainted(42, 20) && drawing.isPainted(57, 20))
    }

    @Test
    func `the corners of a block at its top and at its foot differ`() {
        let corners = Corners(upper: 8, lower: 0)
        let block = Mark.Block(box: Self.box, corners: corners, outline: nil)
        let drawing = Drawing([Mark(.block(block), .ink)])
        #expect(!drawing.isPainted(20, 30) && !drawing.isPainted(59, 30))
        #expect(drawing.isPainted(20, 49) && drawing.isPainted(59, 49))
    }

    @Test
    func `a frame has two sides and a foot but no top`() {
        let frame = Mark.Frame(box: Self.box, radius: 6, width: 2)
        let drawing = Drawing([Mark(.frame(frame), .ink)])
        #expect(drawing.isPainted(20, 32) && drawing.isPainted(59, 32))
        #expect(drawing.isPainted(40, 49))
        #expect(!drawing.isPainted(40, 30) && !drawing.isPainted(40, 40))
        // Its corners are round.
        #expect(!drawing.isPainted(20, 49) && !drawing.isPainted(59, 49))
    }

    @Test
    func `an outline is filled, or a line along its pieces`() {
        let corners = [
            Spot(left: 20, top: 20), Spot(left: 80, top: 20), Spot(left: 50, top: 60),
        ]
        let triangle = Mark.Outline(points: corners, isClosed: true, width: nil)
        let area = Drawing([Mark(.outline(triangle), .ink)])
        #expect(area.isPainted(50, 30) && !area.isPainted(25, 50))
        let pieces = Mark.Outline(points: corners, isClosed: false, width: 4)
        let drawnPieces = Drawing([Mark(.outline(pieces), .ink)])
        #expect(drawnPieces.isPainted(50, 20) && !drawnPieces.isPainted(50, 35))
        // An open line has no piece from its end back to its beginning.
        #expect(drawnPieces.isPainted(65, 39) && !drawnPieces.isPainted(35, 39))
    }

    @Test
    func `a fade is full up to one place and gone from another one on`() {
        let fade = Mark.Fade(box: Self.box, full: 30, empty: 50)
        let drawing = Drawing([Mark(.fade(fade), .ink)])
        let shades = [22, 28, 40, 48, 55].map { drawing.brightness($0, 40) }
        #expect(shades[0] == shades[1] && shades[1] < shades[2] && shades[2] < shades[3])
        #expect(shades[4] == 255)
        // An open one takes away what lies behind it.
        let strip = Mark(Self.filled, .ink)
        let faded = Drawing([strip, Mark(.fade(fade), .open)])
        #expect(!faded.isPainted(25, 40) && faded.isPainted(55, 40))
    }

    @Test
    func `an open mark takes away what lies behind it and nothing in front of it`() {
        let line = Mark.Line(
            start: Spot(left: 0, top: 40),
            end: Spot(left: 99, top: 40),
            width: 8,
        )
        let hole = Mark(.line(line), .open)
        let ink = Mark(Self.filled, .ink)
        #expect(!Drawing([ink, hole]).isPainted(40, 40))
        #expect(Drawing([ink, hole]).isPainted(40, 32))
        #expect(Drawing([hole, ink]).isPainted(40, 40))
    }

    @Test
    func `the longest text that fits its room is drawn`() {
        let texts = ["September of the year", "September", "Sep"]
        let room = Box(left: 10, top: 40, width: 80, height: 19)
        let label = HoursScreen.Label(texts: texts, Self.text, room: room, .leading)
        let drawing = Drawing([Mark(.label(label), .ink)])
        #expect(drawing.isPainted(from: 10, to: 35))
        #expect(drawing.isPainted(from: 45, to: 75))
        #expect(!drawing.isPainted(from: 85, to: 100))
    }

    @Test
    func `a text in the middle has as much space on its left as on its right`() {
        let room = Box(left: 10, top: 40, width: 80, height: 19)
        let label = HoursScreen.Label(texts: ["Sep"], Self.text, room: room, .center)
        let drawing = Drawing([Mark(.label(label), .ink)])
        #expect(drawing.isPainted(from: 40, to: 60))
        #expect(!drawing.isPainted(from: 0, to: 35) && !drawing.isPainted(from: 65, to: 100))
    }

    @Test
    func `a text at the right edge ends with its room`() {
        let room = Box(left: 10, top: 40, width: 80, height: 19)
        let label = HoursScreen.Label(texts: ["Sep"], Self.text, room: room, .trailing)
        let drawing = Drawing([Mark(.label(label), .ink)])
        #expect(drawing.isPainted(from: 80, to: 90))
        #expect(!drawing.isPainted(from: 0, to: 60) && !drawing.isPainted(from: 91, to: 100))
    }

    @Test
    func `a text has the size of its style`() {
        let room = Box(left: 0, top: 20, width: 100, height: 60)
        let large = TextStyle(size: 40, weight: .bold)
        let label = HoursScreen.Label(texts: ["Sep"], large, room: room, .center)
        let drawing = Drawing([Mark(.label(label), .ink)])
        #expect(drawing.isPainted(from: 15, to: 35) && drawing.isPainted(from: 65, to: 85))
    }

    @Test
    func `a text without room is not drawn`() {
        let room = Box(left: 10, top: 40, width: 8, height: 19)
        let label = HoursScreen.Label(
            texts: ["September", "Sep"],
            Self.text,
            room: room,
            .leading,
        )
        #expect(!Drawing([Mark(.label(label), .ink)]).isPainted(from: 0, to: 100))
    }
}
