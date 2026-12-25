import AppKit
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("Where the ways back, to the rules and to the settings stand")
struct HomeControlsTests {
    private let test: TestSession
    private let bar = WindowBar()
    /// The screen as a window with a bar shows it.
    private let host: NSHostingView<AnyView>

    init() throws {
        test = try TestSession()
        let screen = RootView(session: test.session).environment(bar)
        host = NSHostingView(rootView: AnyView(screen))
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
        #expect(bar.figures?.week.name.title == "This week")
        #expect(bar.figures?.today == nil)
        test.session.take(.move(2))
        test.rest()
        try await draw()
        #expect(bar.figures?.week.name.title == "Week 4")
        #expect(bar.figures?.today?.isAhead == false)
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
