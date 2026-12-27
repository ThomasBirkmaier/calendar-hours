import AppKit
import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The settings and their window close together", .timeLimit(.minutes(1)))
struct SettingsWatchTests {
    /// A window that notes when something wants to close it.
    @MainActor
    @Observable
    final class Pane {
        var isShown = true
        var closings = 0

        deinit {
            // Nothing has to be given back.
        }
    }

    /// The watch, as long as its window is there.
    private struct Shown: View {
        let session: Session
        let pane: Pane

        var body: some View {
            if pane.isShown {
                SettingsWatch(session: session) { pane.closings += 1 }
            }
        }
    }

    private let source = EvenSource(today: .wednesday)
    private let test: TestSession
    private let pane = Pane()
    private let host: NSHostingView<Shown>

    private var isOpen: Bool { test.session.screen.place.beside != nil }

    init() async throws {
        test = try TestSession(source: source)
        await test.follow()
        WideWindow.sheet.open(test)
        host = NSHostingView(rootView: Shown(session: test.session, pane: pane))
        host.frame = CGRect(x: 0, y: 0, width: 40, height: 40)
    }

    /// Runs what the views do after a change until a condition holds.
    private func draw(until condition: () -> Bool) async throws {
        while !condition() {
            host.layoutSubtreeIfNeeded()
            try await Task.sleep(for: .milliseconds(10))
        }
    }

    @Test
    func `they open with the window and close with it`() async throws {
        #expect(!isOpen)
        try await draw { isOpen }
        pane.isShown = false
        try await draw { !isOpen }
        #expect(pane.closings == 0)
    }

    @Test
    func `the window closes when something else closes them`() async throws {
        try await draw { isOpen }
        test.session.take(.tap(.settings(nil)))
        try await draw { pane.closings > 0 }
        #expect(pane.closings == 1 && !isOpen)
    }

    @Test
    func `a window that an alert still covers closes once this has gone`() async throws {
        let ends = NSWindow.didEndSheetNotification
        try await draw { isOpen }
        NotificationCenter.default.post(name: ends, object: nil)
        #expect(pane.closings == 0)
        test.session.deleteSettings()
        try await draw { pane.closings == 1 }
        NotificationCenter.default.post(name: ends, object: nil)
        #expect(pane.closings == 2 && !isOpen)
    }

    @Test
    func `both close when the app may not read the calendars any more`() async throws {
        try await draw { isOpen }
        source.denyAccess()
        await test.until { !$0.hasAccess }
        try await draw { pane.closings > 0 }
        #expect(pane.closings == 1 && !isOpen)
    }
}
