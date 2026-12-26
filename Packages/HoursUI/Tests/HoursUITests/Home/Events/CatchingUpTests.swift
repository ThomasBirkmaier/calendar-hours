import CoreGraphics
import SwiftUI
import Testing

@testable import HoursUI

@Suite("The way of the rows after their scroll view")
struct CatchingUpTests {
    /// Returns how far below its place a row stands, once the rows have made up for a part of the
    /// way.
    private static func distance(way: Double, made: Double) -> Double {
        var effect = CatchingUp(way: way)
        effect.animatableData = made
        let point = CGPoint(x: 7, y: 100)
        let moved = point.applying(effect.effectValue(size: .zero))
        #expect(moved.x == 7)
        return moved.y - 100
    }

    @Test
    func `the rows begin where they stood and end in their place`() {
        #expect(Self.distance(way: 300, made: 0) == 300)
        #expect(Self.distance(way: 300, made: 120) == 180)
        #expect(Self.distance(way: 300, made: 300) == 0)
        #expect(Self.distance(way: -510, made: 0) == -510)
    }

    @Test
    func `rows that have nowhere to go stand in their place`() {
        #expect(CatchingUp(way: 300).effectValue(size: .zero) == ProjectionTransform())
    }
}
