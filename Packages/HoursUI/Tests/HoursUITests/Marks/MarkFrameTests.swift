import CoreGraphics
import Testing

@testable import HoursScreen
@testable import HoursUI

@Suite("The area of a mark")
struct MarkFrameTests {
    private static let box = Box(left: 20, top: 30, width: 40, height: 20)

    @Test
    func `a mark lies within its area`() {
        let line = Mark.Form.line(Spot(left: 60, top: 40), Spot(left: 20, top: 40), width: 2)
        let dot = Mark.Form.dot(Spot(left: 50, top: 20), radius: 3)
        let label = Mark.Form.label(HoursScreen.Label(texts: ["Sep"], room: Self.box, .center))
        #expect(line.frame == CGRect(x: 18, y: 38, width: 44, height: 4))
        #expect(dot.frame == CGRect(x: 47, y: 17, width: 6, height: 6))
        #expect(label.frame == CGRect(x: 20, y: 30, width: 40, height: 20))
        #expect(Mark.Form.block(Self.box, radius: 4, isFilled: true).frame == label.frame)
    }

    @Test
    func `only a label is a text`() {
        #expect(Mark.Form.label(HoursScreen.Label(texts: [], room: Self.box, .center)).isText)
        #expect(!Mark.Form.block(Self.box, radius: 4, isFilled: true).isText)
    }
}
