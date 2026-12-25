import CoreGraphics
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("What the reports of the recognisers mean")
struct GestureTests {
    @Test(arguments: [
        (CGPoint(x: -900, y: 30), Drag.Axis.across), (CGPoint(x: 40, y: 700), .down),
    ])
    func `the speed says where a finger goes that has no way yet`(speed: CGPoint, axis: Drag.Axis) {
        let reader = DragReader()
        #expect(reader.read(.begins, way: .zero, speed: speed) == [.begins(axis), .moves(0)])
    }

    @Test
    func `the first points say in which direction a finger goes`() {
        let reader = DragReader()
        let across = CGPoint(x: -14, y: 9)
        #expect(
            reader.read(.begins, way: across, speed: .zero) == [.begins(.across), .moves(-14)]
        )
        let later = CGPoint(x: -20, y: 90)
        #expect(reader.read(.goesOn, way: later, speed: .zero) == [.moves(-20)])
        let speed = CGPoint(x: -300, y: 900)
        #expect(reader.read(.ends, way: later, speed: speed) == [.moves(-20), .ends(speed: -300)])
    }

    @Test
    func `a finger that goes down opens the week`() {
        let reader = DragReader()
        let down = CGPoint(x: 3, y: 12)
        #expect(reader.read(.begins, way: down, speed: .zero) == [.begins(.down), .moves(12)])
        #expect(reader.read(.isLost, way: down, speed: .zero) == [.lost])
    }

    @Test(arguments: [
        (Drag.begins(.across), true), (.moves(3), true), (.ends(speed: 40), false), (.lost, false),
    ])
    func `a finger pulls from its first report to its last`(drag: Drag, isHeld: Bool) {
        #expect(drag.isHeld == isHeld)
    }

    @Test
    func `two fingers zoom from the first report on`() {
        #expect(Pinch.read(.begins, factor: 1.1) == [.begins, .moves(1.1)])
        #expect(Pinch.read(.goesOn, factor: 2) == [.moves(2)])
        #expect(Pinch.read(.ends, factor: 2) == [.ends])
        #expect(Pinch.read(.isLost, factor: 2) == [.lost])
    }
}
