import AppKit
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The keys in the window of the settings", .timeLimit(.minutes(1)))
struct SettingsKeysTests {
    /// Counts how often the window closes.
    @MainActor
    private final class Count {
        var closings = 0

        deinit {
            // Nothing has to be given back.
        }
    }

    private let test: TestSession
    private let count = Count()

    init() async throws {
        test = try TestSession()
        await test.follow()
        WideWindow.sheet.open(test)
        test.session.take(.tap(.settings(.goal)))
    }

    /// Returns a window that shows what the settings say now.
    private func window() async throws -> NSWindow {
        let page = try #require(try test.figures().settingsBeside)
        let window = NSWindow(
            contentRect: CGRect(x: 0, y: 0, width: 440, height: 500),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false,
        )
        window.isReleasedWhenClosed = false
        let sheet = SettingsSheet(
            page: page,
            start: nil,
            highest: 640,
            formats: test.session.formats,
        ) { tap in
            test.session.take(tap) { Issue.record("Nothing else has to be opened.") }
        }
        .modifier(
            SettingsKeys(page: page, session: test.session) { tap in
                test.session.take(tap) { Issue.record("Nothing else has to be opened.") }
            } close: {
                count.closings += 1
            }
        )
        window.contentView = NSHostingView(rootView: sheet)
        window.contentView?.layoutSubtreeIfNeeded()
        try await Task.sleep(for: .milliseconds(50))
        return window
    }

    /// Returns the key Escape as the system hands it to a window.
    private func escape(in window: NSWindow) throws -> NSEvent {
        try #require(
            NSEvent.keyEvent(
                with: .keyDown,
                location: .zero,
                modifierFlags: [],
                timestamp: 0,
                windowNumber: window.windowNumber,
                context: nil,
                characters: "\u{1B}",
                charactersIgnoringModifiers: "\u{1B}",
                isARepeat: false,
                keyCode: 53,
            )
        )
    }

    @Test
    func `the key Escape closes the open question and then the window`() async throws {
        let first = try await window()
        #expect(first.performKeyEquivalent(with: try escape(in: first)))
        #expect(test.session.screen.place.beside == .settings(nil) && count.closings == 0)
        let second = try await window()
        #expect(second.performKeyEquivalent(with: try escape(in: second)))
        #expect(test.session.screen.place.beside == .settings(nil) && count.closings == 1)
    }
}
