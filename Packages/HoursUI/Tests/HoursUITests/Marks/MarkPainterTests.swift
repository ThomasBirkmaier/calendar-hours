import Testing

@testable import HoursScreen
@testable import HoursUI

@MainActor
@Suite("Marks on the canvas")
struct MarkPainterTests {
    private static let box = Box(left: 20, top: 30, width: 40, height: 20)

    @Test
    func `a filled block fills its box and nothing else`() {
        let drawing = Drawing([Mark(.block(Self.box, radius: 4, isFilled: true), .site)])
        #expect(drawing.isPainted(40, 40))
        #expect(drawing.isPainted(20, 40) && drawing.isPainted(59, 40))
        #expect(!drawing.isPainted(19, 40) && !drawing.isPainted(60, 40))
        #expect(!drawing.isPainted(20, 30))
    }

    @Test
    func `an outline lies inside of its box`() {
        let drawing = Drawing([Mark(.block(Self.box, radius: 4, isFilled: false), .site)])
        #expect(!drawing.isPainted(40, 40))
        #expect(drawing.isPainted(20, 40) && drawing.isPainted(59, 40))
        #expect(!drawing.isPainted(19, 40) && !drawing.isPainted(60, 40))
    }

    @Test
    func `a mark is as strong as its opacity`() {
        let block = Mark.Form.block(Self.box, radius: 4, isFilled: true)
        let shades = [1, 0.5, 0]
            .map { opacity in
                Drawing([Mark(form: block, tone: .ink, opacity: opacity)]).brightness(40, 40)
            }
        #expect(shades[0] < shades[1] && shades[1] < shades[2])
        #expect(shades[2] == 255)
    }

    @Test
    func `the last mark lies in front`() {
        let ink = Mark(.block(Self.box, radius: 4, isFilled: true), .ink)
        let soft = Mark(.block(Self.box, radius: 4, isFilled: true), .soft)
        #expect(Drawing([ink]).brightness(40, 40) < Drawing([soft]).brightness(40, 40))
        #expect(Drawing([ink, soft]).brightness(40, 40) == Drawing([soft]).brightness(40, 40))
        #expect(Drawing([soft, ink]).brightness(40, 40) == Drawing([ink]).brightness(40, 40))
    }

    @Test
    func `a dot and a line lie where the picture puts them`() {
        let line = Mark.Form.line(
            Spot(left: 10, top: 80),
            Spot(left: 90, top: 80),
            width: 2,
        )
        let drawing = Drawing([
            Mark(.dot(Spot(left: 50, top: 20), radius: 3), .today), Mark(line, .ink),
        ])
        #expect(drawing.isPainted(50, 20) && !drawing.isPainted(50, 25))
        #expect(drawing.isPainted(50, 80) && !drawing.isPainted(50, 83))
        #expect(!drawing.isPainted(5, 80) && !drawing.isPainted(95, 80))
    }

    @Test
    func `the longest text that fits its room is drawn`() {
        let texts = ["September of the year", "September", "Sep"]
        let room = Box(left: 10, top: 40, width: 80, height: 19)
        let label = HoursScreen.Label(texts: texts, room: room, .leading)
        let drawing = Drawing([Mark(.label(label), .ink)])
        #expect(drawing.isPainted(from: 10, to: 35))
        #expect(drawing.isPainted(from: 45, to: 75))
        #expect(!drawing.isPainted(from: 85, to: 100))
    }

    @Test
    func `a text in the middle has as much space on its left as on its right`() {
        let room = Box(left: 10, top: 40, width: 80, height: 19)
        let label = HoursScreen.Label(texts: ["Sep"], room: room, .center)
        let drawing = Drawing([Mark(.label(label), .ink)])
        #expect(drawing.isPainted(from: 40, to: 60))
        #expect(!drawing.isPainted(from: 0, to: 35) && !drawing.isPainted(from: 65, to: 100))
    }

    @Test
    func `a text without room is not drawn`() {
        let room = Box(left: 10, top: 40, width: 8, height: 19)
        let label = HoursScreen.Label(texts: ["September", "Sep"], room: room, .leading)
        #expect(!Drawing([Mark(.label(label), .ink)]).isPainted(from: 0, to: 100))
    }
}
