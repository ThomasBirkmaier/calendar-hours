import AppKit
import Testing

@testable import HoursUI

@MainActor
@Suite("Whether the person goes by keys")
struct KeySightTests {
    private let sight = KeySight()

    private func press(_ flags: NSEvent.ModifierFlags = []) throws {
        let event = NSEvent.keyEvent(
            with: .keyDown,
            location: .zero,
            modifierFlags: flags,
            timestamp: 0,
            windowNumber: 0,
            context: nil,
            characters: "\t",
            charactersIgnoringModifiers: "\t",
            isARepeat: false,
            keyCode: 48,
        )
        sight.note(try #require(event))
    }

    private func click(_ type: NSEvent.EventType) throws {
        let event = NSEvent.mouseEvent(
            with: type,
            location: .zero,
            modifierFlags: [],
            timestamp: 0,
            windowNumber: 0,
            context: nil,
            eventNumber: 0,
            clickCount: 1,
            pressure: 1,
        )
        sight.note(try #require(event))
    }

    @Test
    func `nobody goes by keys at the start`() {
        #expect(!sight.isByKeys)
    }

    @Test(arguments: [NSEvent.EventType.leftMouseDown, .rightMouseDown])
    func `a key says so until the next click`(click type: NSEvent.EventType) throws {
        try press()
        #expect(sight.isByKeys)
        try press(.shift)
        #expect(sight.isByKeys)
        try click(type)
        #expect(!sight.isByKeys)
    }

    @Test
    func `a command of the menu says nothing of it`() throws {
        try press(.command)
        #expect(!sight.isByKeys)
        try press()
        try press([.command, .shift])
        #expect(sight.isByKeys)
    }
}
