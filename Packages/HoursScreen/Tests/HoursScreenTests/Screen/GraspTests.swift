import Foundation
import HoursCore
import Testing

@testable import HoursScreen

struct GraspTests {
    /// A finger that comes down in the middle of the glass.
    private static let onGlass = Scroll.touched(0, finger: Spot(left: 220, top: 600))

    @Test
    func `the strip knows a finger until it leaves, and not only until the momentum ends`() {
        var screen = Screen.on()
        screen.scroll(Self.onGlass, at: start)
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
        screen.scroll(Self.onGlass, at: start)
        screen.scroll(.lifted, at: start + 0.08)
        let grasps = (0..<120).map { screen.pose(at: start + Double($0) * frame).grasp }
        #expect((grasps.max() ?? 0) > 0.3)
        #expect(zip(grasps, grasps.dropFirst()).allSatisfy { abs($0 - $1) < 0.1 })
        #expect(grasps.last.map { abs($0) < 0.001 } == true)
    }

    @Test(arguments: OtherHand.allCases)
    func `what takes the strip out of the hand lets the glass go`(other: OtherHand) {
        var screen = Screen.on()
        screen.scroll(Self.onGlass, at: start)
        other.act(on: &screen, at: start + 1)
        screen.scroll(.rested, at: start + 2)
        #expect(screen.pose(at: start + 5).grasp == 0)
    }

    @Test
    func `only a finger that comes down on the glass makes it grow`() {
        let screen = Screen.on()
        let glass = RunnerShape(on: screen.scale(at: start)).rest
        let fingers = [
            Spot(left: glass.middle, top: glass.top + 1),
            Spot(left: glass.left + 1, top: glass.bottom - 1),
            Spot(left: glass.right + 1, top: glass.bottom - 1),
            Spot(left: glass.left - 1, top: glass.bottom - 1),
            Spot(left: glass.middle, top: glass.top - 1),
            Spot(left: glass.middle, top: glass.bottom + 1),
        ]
        let sizes = fingers.map { finger in
            var held = screen
            held.scroll(.touched(0, finger: finger), at: start)
            held.scroll(.moved(5), at: start + 0.1)
            return held.pose(at: start + 5).grasp
        }
        #expect(sizes == [1, 1, 0, 0, 0, 0])
    }

    @Test
    func `the glass that has gone away under a finger stays grown until the finger leaves`() {
        var screen = Screen.on()
        screen.take(.tap(.hours(.year)), at: start)
        let glass = RunnerShape(on: screen.scale(at: start + 5)).rest
        let finger = Spot(left: glass.middle, top: glass.bottom - 20)
        screen.scroll(.touched(0, finger: finger), at: start + 5)
        screen.scroll(.moved(-150), at: start + 6)
        #expect(screen.pose(at: start + 7).grasp == 1)
        #expect(RunnerShape(on: screen.scale(at: start + 7)).rest.middle != glass.middle)
        screen.scroll(.lifted, at: start + 7)
        #expect(screen.pose(at: start + 9).grasp == 0)
    }

    @Test
    func `with less motion the glass grows as fast but does not swing`() {
        var screen = Screen.on()
        screen.reducesMotion = true
        screen.scroll(Self.onGlass, at: start)
        let grasps = (0..<120).map { screen.pose(at: start + Double($0) * frame).grasp }
        #expect(grasps[0] == 0 && grasps[24] > 0.9 && grasps[119] == 1)
        #expect(zip(grasps, grasps.dropFirst()).allSatisfy { $0 <= $1 && $1 <= 1 })
        // What the finger moves goes on under the glass without starting it anew.
        screen.scroll(.moved(3), at: start + 0.1)
        #expect(abs(screen.pose(at: start + 0.2).grasp - grasps[24]) < 1e-6)
        screen.scroll(.lifted, at: start + 2)
        #expect(screen.pose(at: start + 2.1).grasp > 0 && screen.pose(at: start + 4).grasp == 0)
    }
}
