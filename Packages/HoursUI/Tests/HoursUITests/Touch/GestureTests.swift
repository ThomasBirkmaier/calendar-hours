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
        let place = CGPoint(x: 300, y: 80)
        let drags = reader.read(.begins, at: place, way: .zero, speed: speed)
        #expect(drags == [.begins(axis, from: Spot(left: 300, top: 80)), .moves(0)])
    }

    @Test
    func `the first points say in which direction a finger goes`() {
        let reader = DragReader()
        let place = CGPoint(x: 286, y: 89)
        let across = CGPoint(x: -14, y: 9)
        // What lies under the finger counts where it came down.
        #expect(
            reader.read(.begins, at: place, way: across, speed: .zero)
                == [.begins(.across, from: Spot(left: 300, top: 80)), .moves(-14)]
        )
        let later = CGPoint(x: -20, y: 90)
        #expect(reader.read(.goesOn, at: place, way: later, speed: .zero) == [.moves(-20)])
        let speed = CGPoint(x: -300, y: 900)
        #expect(
            reader.read(.ends, at: place, way: later, speed: speed)
                == [.moves(-20), .ends(speed: -300)]
        )
    }

    @Test
    func `a finger that goes down opens the week`() {
        let reader = DragReader()
        let (place, down) = (CGPoint(x: 103, y: 92), CGPoint(x: 3, y: 12))
        #expect(
            reader.read(.begins, at: place, way: down, speed: .zero)
                == [.begins(.down, from: Spot(left: 100, top: 80)), .moves(12)]
        )
        #expect(reader.read(.isLost, at: place, way: down, speed: .zero) == [.lost])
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
