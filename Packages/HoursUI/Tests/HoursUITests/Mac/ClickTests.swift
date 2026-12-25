import AppKit
import Testing

@testable import HoursUI

@Suite("Which events belong to one click")
struct ClickTests {
    /// Returns an event of the mouse.
    private static func event(_ kind: NSEvent.EventType, _ number: Int) throws -> NSEvent {
        try #require(
            NSEvent.mouseEvent(
                with: kind,
                location: .zero,
                modifierFlags: [],
                timestamp: 0,
                windowNumber: 0,
                context: nil,
                eventNumber: number,
                clickCount: 1,
                pressure: 0,
            )
        )
    }

    @Test
    func `both ends of a click have the same number, and nothing else has one`() throws {
        #expect(try Self.event(.leftMouseDown, 7).click == 7)
        #expect(try Self.event(.leftMouseUp, 7).click == 7)
        #expect(try Self.event(.mouseMoved, 7).click == nil)
    }
}
