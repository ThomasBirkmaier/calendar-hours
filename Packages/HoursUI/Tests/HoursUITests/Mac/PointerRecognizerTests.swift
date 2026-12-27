import AppKit
import Testing

@testable import HoursUI

@MainActor
@Suite("What the button of a pointer tells")
struct PointerRecognizerTests {
    @Test
    func `it is down before the pointer moves, and up once the system lets it go`() throws {
        let recognizer = PointerRecognizer()
        let view = NSView()
        view.addGestureRecognizer(recognizer)
        var told: [Bool] = []
        recognizer.press = { told.append($0) }
        let event = NSEvent.mouseEvent(
            with: .leftMouseDown,
            location: .zero,
            modifierFlags: [],
            timestamp: 0,
            windowNumber: 0,
            context: nil,
            eventNumber: 0,
            clickCount: 1,
            pressure: 1,
        )
        recognizer.mouseDown(with: try #require(event))
        #expect(told == [true])
        recognizer.reset()
        #expect(told == [true, false])
    }
}
