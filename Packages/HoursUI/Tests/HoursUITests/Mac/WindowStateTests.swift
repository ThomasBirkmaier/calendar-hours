import AppKit
import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("What the bar and the menus know of the window")
struct WindowStateTests {
    private let test: TestSession
    private let window = WindowState()
    /// The content of the window.
    private let host: NSHostingView<MainWindow>

    init() throws {
        test = try TestSession()
        host = NSHostingView(rootView: MainWindow(session: test.session, window: window))
        host.frame = CGRect(x: 0, y: 0, width: 440, height: 860)
    }

    /// Draws the screen, which also runs what it does after a change.
    private func draw() async throws {
        host.layoutSubtreeIfNeeded()
        try await Task.sleep(for: .milliseconds(20))
        host.layoutSubtreeIfNeeded()
    }

    @Test
    func `the bar of a window tells of the figures that the window shows`() async throws {
        await test.follow()
        try await draw()
        #expect(window.bar.figures?.week.name.title == "This week")
        #expect(window.bar.figures?.today == nil)
        test.session.take(.move(2))
        test.rest()
        try await draw()
        #expect(window.bar.figures?.week.name.title == "Week 4")
        #expect(window.bar.figures?.today?.isAhead == false)
    }

    @Test
    func `the menus know where the person is, from the start and after a step`() async throws {
        try await draw()
        #expect(window.place == test.session.screen.place)
        test.finish(.tap(.hours(.year)))
        try await draw()
        #expect(window.place == test.session.screen.place && window.place?.unit == .year)
    }

    @Test
    func `the rules go only when they are on show`() {
        test.session.closeRules()
        #expect(!test.session.screen.place.showsRules)
        test.session.take(.rules)
        #expect(test.session.screen.place.showsRules)
        test.session.closeRules()
        #expect(!test.session.screen.place.showsRules)
    }
}
