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
    func `both ends of a click tell its number, and a movement tells none`() throws {
        #expect(try Self.event(.leftMouseDown, 7).click == 7)
        #expect(try Self.event(.leftMouseUp, 7).click == 7)
        #expect(try Self.event(.mouseMoved, 7).click == nil)
    }

    @Test
    func `the click that has hidden the rules does not show them again, but the next one does`() {
        var closing = ClosingClick()
        #expect(closing.allows(7))
        closing.note(7)
        #expect(!closing.allows(7))
        #expect(closing.allows(8) && closing.allows(nil))
        closing.note(nil)
        #expect(closing.allows(7), "A key has hidden them")
    }
}
