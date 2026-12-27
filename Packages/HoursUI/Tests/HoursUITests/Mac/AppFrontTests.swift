import AppKit
import HoursCore
import HoursDevice
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("Coming back to a window that stood open behind another app", .timeLimit(.minutes(1)))
struct AppFrontTests {
    private let test: TestSession
    private let host: NSHostingView<RootView>

    init() async throws {
        test = try TestSession(on: .january(15))
        host = NSHostingView(rootView: RootView(session: test.session))
        host.frame = CGRect(x: 0, y: 0, width: 440, height: 860)
        await test.follow()
        try await draw()
        report(NSApplication.didBecomeActiveNotification)
        test.session.take(.tap(.hours(.year)))
        test.rest()
    }

    /// Draws the screen, which also lets it hear what is reported.
    private func draw() async throws {
        host.layoutSubtreeIfNeeded()
        try await Task.sleep(for: .milliseconds(20))
        host.layoutSubtreeIfNeeded()
    }

    private func report(_ name: Notification.Name) {
        NotificationCenter.default.post(name: name, object: nil)
    }

    @Test
    func `[SR-09f5de7985f6/AK-jg0z] on another day it starts in the current week`() {
        report(NSApplication.didResignActiveNotification)
        test.clock.go(to: .january(18), hour: 8)
        #expect(test.session.screen.place.open == .hours(.year))
        report(NSApplication.didBecomeActiveNotification)
        #expect(test.session.screen.place.open == nil)
        #expect(test.session.strip.value == "This week, 18 to 24 January")
    }

    @Test
    func `[SR-09f5de7985f6/AK-z69y] on the same day everything is as it was`() {
        report(NSApplication.didResignActiveNotification)
        test.clock.go(to: .january(15), hour: 17)
        let changes = test.session.model.changes
        report(NSApplication.didBecomeActiveNotification)
        #expect(test.session.screen.place.open == .hours(.year))
        // The calendars are looked at anew, because a change may not have been reported.
        #expect(test.session.model.changes == changes + 1)
    }
}
