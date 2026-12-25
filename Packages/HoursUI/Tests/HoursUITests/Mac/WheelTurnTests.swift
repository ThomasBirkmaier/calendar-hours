import AppKit
import Testing

@testable import HoursUI

@Suite("What an event of the wheel says")
struct WheelTurnTests {
    /// Returns an event that scrolls the content down and to the right.
    private static func event(in unit: CGScrollEventUnit) throws -> CGEvent {
        try #require(
            CGEvent(
                scrollWheelEvent2Source: nil,
                units: unit,
                wheelCount: 2,
                wheel1: 3,
                wheel2: 12,
                wheel3: 0,
            )
        )
    }

    @Test
    func `points and notches are told apart`() throws {
        let points = WheelTurn(try #require(NSEvent(cgEvent: try Self.event(in: .pixel))))
        #expect(points.isPrecise && points.way == CGVector(dx: 12, dy: 3))
        let notches = WheelTurn(try #require(NSEvent(cgEvent: try Self.event(in: .line))))
        #expect(!notches.isPrecise && notches.way.dx > 0 && notches.way.dy > 0)
    }

    @Test(arguments: [
        (0, 0, false, false), (1, 0, true, false), (2, 0, false, false), (0, 2, false, true),
        // Two fingers that lie there and have not moved yet.
        (128, 0, true, false),
    ])
    func `the fingers and their momentum are told apart`(
        phase: Int64,
        momentum: Int64,
        isFirst: Bool,
        isMomentum: Bool,
    ) throws {
        let event = try Self.event(in: .pixel)
        event.setIntegerValueField(.scrollWheelEventScrollPhase, value: phase)
        event.setIntegerValueField(.scrollWheelEventMomentumPhase, value: momentum)
        let turn = WheelTurn(try #require(NSEvent(cgEvent: event)))
        #expect(turn.isFirst == isFirst)
        #expect(turn.isMomentum == isMomentum)
    }
}
