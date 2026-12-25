import CoreGraphics
import Testing

@testable import HoursUI

@Suite("What the trackpad and the wheel mean")
struct SwipeReaderTests {
    /// Returns a report of the trackpad.
    private static func pad(
        _ way: CGVector,
        at time: Double,
        isFirst: Bool = false,
        isMomentum: Bool = false,
    ) -> WheelTurn {
        WheelTurn(way: way, isPrecise: true, isFirst: isFirst, isMomentum: isMomentum, time: time)
    }

    private static func wheel(_ way: CGVector) -> WheelTurn {
        WheelTurn(way: way, isPrecise: false, isFirst: false, isMomentum: false, time: 1)
    }

    @Test
    func `a swipe to the side moves the strip from everywhere`() {
        var reader = SwipeReader()
        let first = Self.pad(CGVector(dx: -6, dy: 2), at: 1, isFirst: true)
        #expect(reader.read(first, isOverStrip: false) == [.begins, .moves(-6)])
        let next = Self.pad(CGVector(dx: -9, dy: 30), at: 1.01)
        #expect(reader.read(next, isOverStrip: false) == [.moves(-9)])
        let momentum = Self.pad(CGVector(dx: -5, dy: 0), at: 1.05, isMomentum: true)
        #expect(reader.read(momentum, isOverStrip: false) == [.runsOn(-5)])
    }

    @Test
    func `a swipe that sets out upright does nothing until the next one`() {
        var reader = SwipeReader()
        let first = Self.pad(CGVector(dx: 3, dy: 5), at: 1, isFirst: true)
        #expect(reader.read(first, isOverStrip: true).isEmpty)
        let turned = Self.pad(CGVector(dx: 40, dy: 0), at: 1.05)
        #expect(reader.read(turned, isOverStrip: true).isEmpty)
        let next = Self.pad(CGVector(dx: 40, dy: 0), at: 1.1, isFirst: true)
        #expect(reader.read(next, isOverStrip: true) == [.begins, .moves(40)])
    }

    @Test
    func `the first way decides, and not fingers that only lie there`() {
        var reader = SwipeReader()
        #expect(reader.read(Self.pad(.zero, at: 1, isFirst: true), isOverStrip: true).isEmpty)
        let first = Self.pad(CGVector(dx: 4, dy: 1), at: 1.02)
        #expect(reader.read(first, isOverStrip: true) == [.begins, .moves(4)])
    }

    @Test(arguments: [(1.08, false), (1.1, true)])
    func `a pause begins a new swipe where the system tells no beginning`(
        time: Double,
        isNew: Bool,
    ) {
        var reader = SwipeReader()
        #expect(reader.read(Self.pad(CGVector(dx: 0, dy: 9), at: 1), isOverStrip: true).isEmpty)
        let next = reader.read(Self.pad(CGVector(dx: 9, dy: 0), at: time), isOverStrip: true)
        #expect(next == (isNew ? [.begins, .moves(9)] : []))
    }

    @Test
    func `a notch of a wheel is one week, however fast it turns`() {
        var reader = SwipeReader()
        let down = Self.wheel(CGVector(dx: 0, dy: -7.5))
        #expect(reader.read(down, isOverStrip: true) == [.turns(weeks: 1)])
        #expect(reader.read(down, isOverStrip: false).isEmpty)
        let left = Self.wheel(CGVector(dx: 1, dy: 0))
        #expect(reader.read(left, isOverStrip: true) == [.turns(weeks: -1)])
        #expect(reader.read(Self.wheel(.zero), isOverStrip: true).isEmpty)
    }
}
