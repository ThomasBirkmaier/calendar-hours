import Foundation
import Testing

@testable import HoursScreen

struct GraspTests {
    @Test
    func `the strip knows a finger until it leaves, and not only until the momentum ends`() {
        var screen = Screen.on()
        screen.scroll(.touched(0), at: start)
        #expect(screen.pose(at: start).grasp == 0)
        // It swings a little beyond its end, like a spring of the stiffness 420 with 0.55 of the
        // friction that lets nothing swing.
        let grasps = (0..<60).map { screen.pose(at: start + Double($0) * frame).grasp }
        let most = grasps.max() ?? 0
        #expect(abs(most - 1.126) < 0.001 && grasps.firstIndex(of: most) == 22)
        screen.scroll(.moved(30), at: start + 2)
        #expect(screen.pose(at: start + 2).grasp == 1)
        screen.scroll(.lifted, at: start + 2)
        screen.scroll(.moved(60), at: start + 2.05)
        #expect(screen.touch != nil)
        #expect(screen.pose(at: start + 4).grasp == 0)
    }

    @Test
    func `a finger that is lifted before the glass has grown turns it round evenly`() {
        var screen = Screen.on()
        screen.scroll(.touched(0), at: start)
        screen.scroll(.lifted, at: start + 0.08)
        let grasps = (0..<120).map { screen.pose(at: start + Double($0) * frame).grasp }
        #expect((grasps.max() ?? 0) > 0.3)
        #expect(zip(grasps, grasps.dropFirst()).allSatisfy { abs($0 - $1) < 0.1 })
        #expect(grasps.last.map { abs($0) < 0.001 } == true)
    }

    @Test(arguments: OtherHand.allCases)
    func `what takes the strip out of the hand lets the glass go`(other: OtherHand) {
        var screen = Screen.on()
        screen.scroll(.touched(0), at: start)
        other.act(on: &screen, at: start + 1)
        screen.scroll(.rested, at: start + 2)
        #expect(screen.pose(at: start + 5).grasp == 0)
    }

    @Test
    func `with less motion the glass has its size at once`() {
        var screen = Screen.on()
        screen.reducesMotion = true
        screen.scroll(.touched(0), at: start)
        #expect(screen.pose(at: start).grasp == 1)
        screen.scroll(.lifted, at: start)
        #expect(screen.pose(at: start).grasp == 0)
    }
}
