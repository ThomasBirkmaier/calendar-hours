import CoreGraphics
import Testing

@testable import HoursUI

@Suite("When a pressed pointer moves something")
struct PointerWayTests {
    @Test
    func `a pointer moves something from four points on, and nothing jumps`() {
        var way = PointerWay()
        way.press(at: CGPoint(x: 100, y: 100))
        way.go(to: CGPoint(x: 97, y: 102), at: 1.1)
        #expect(!way.hasBegun)
        way.go(to: CGPoint(x: 96, y: 100), at: 1.2)
        #expect(way.hasBegun)
        #expect(way.take() == 0)
        way.go(to: CGPoint(x: 90, y: 140), at: 1.3)
        way.go(to: CGPoint(x: 76, y: 140), at: 1.4)
        #expect(way.take() == -20)
        #expect(way.take() == 0)
        #expect(way.time == 1.4)
        way.go(to: CGPoint(x: 100, y: 100), at: 1.5)
        #expect(way.take() == 24)
    }

    @Test
    func `the next press begins anew`() {
        var way = PointerWay()
        way.press(at: .zero)
        way.go(to: CGPoint(x: 9, y: 0), at: 1)
        way.press(at: CGPoint(x: 9, y: 0))
        #expect(!way.hasBegun)
        #expect(way.take() == 0)
    }
}
