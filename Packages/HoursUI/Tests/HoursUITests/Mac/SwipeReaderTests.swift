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

    /// Reads the parts of a swipe, one after the other, and returns what each of them means.
    private static func read(_ ways: [(Double, Double)]) -> [[Swipe]] {
        var reader = SwipeReader()
        return ways.enumerated()
            .map { index, way in
                let time = 1 + Double(index) / 100
                let part = pad(CGVector(dx: way.0, dy: way.1), at: time, isFirst: index == 0)
                return reader.read(part, isOverStrip: false)
            }
    }

    @Test
    func `[SR-5ccedf27e2d8/AK-dg9n] a swipe from everywhere moves the strip after 10 points`() {
        #expect(Self.read([(-6, 2), (-4, 0), (-3, 1)]) == [[], [], [.begins, .moves(-3)]])
        #expect(Self.read([(30, 2), (9, 30)]) == [[.begins, .moves(20)], [.moves(9)]])
    }

    @Test(arguments: [(0.0, -1.0), (-1, -1), (-1, 4), (3, 0), (0, 0)])
    func `[SR-5ccedf27e2d8/AK-dtcj] it does not matter how the fingers come down`(
        first: (Double, Double)
    ) {
        let swipes = Self.read([first, (-8, 1), (-8, 1), (-8, 0)]).flatMap(\.self)
        let moved = swipes.reduce(0) { sum, swipe in
            if case .moves(let way) = swipe { sum + way } else { sum }
        }
        #expect(swipes.first == .begins && swipes.dropFirst().allSatisfy { $0 != .begins })
        #expect(moved == first.0 - 24 + 10)
    }

    @Test
    func `[SR-5ccedf27e2d8/AK-jfn6] fingers that drift, or go up and down, move nothing`() {
        let drift = Self.read([(3, 1), (-4, 0), (5, -2), (-6, 0), (2, 1)])
        let upright = Self.read((1...30).map { (Double($0 % 5) * 3, 12) })
        let moves = (drift + upright).flatMap(\.self)
        #expect(moves.isEmpty)
    }

    @Test
    func `momentum moves on only what the fingers have moved, however late it comes`() {
        var reader = SwipeReader()
        let run = Self.pad(CGVector(dx: -40, dy: 0), at: 1.5, isMomentum: true)
        #expect(reader.read(run, isOverStrip: true).isEmpty)
        let short = Self.pad(CGVector(dx: -9, dy: 0), at: 2, isFirst: true)
        #expect(reader.read(short, isOverStrip: true).isEmpty)
        #expect(reader.read(run, isOverStrip: true).isEmpty)
        let swipe = Self.pad(CGVector(dx: -12, dy: 0), at: 1.3, isFirst: true)
        #expect(reader.read(swipe, isOverStrip: true) == [.begins, .moves(-2)])
        #expect(reader.read(run, isOverStrip: true) == [.runsOn(-40)])
    }

    @Test(arguments: [(1.08, false), (1.1, true)])
    func `a pause begins a new swipe where the system tells no beginning`(
        time: Double,
        isNew: Bool,
    ) {
        var reader = SwipeReader()
        #expect(reader.read(Self.pad(CGVector(dx: 0, dy: 40), at: 1), isOverStrip: true).isEmpty)
        let next = reader.read(Self.pad(CGVector(dx: 30, dy: 0), at: time), isOverStrip: true)
        #expect(next == (isNew ? [.begins, .moves(20)] : []))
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
