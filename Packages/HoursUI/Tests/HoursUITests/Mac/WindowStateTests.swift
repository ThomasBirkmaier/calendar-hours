import AppKit
import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("What the bar and the menus know of the window", .timeLimit(.minutes(1)))
struct WindowStateTests {
    private let test: TestSession
    private let clock = WaitClock()
    private let window: WindowState
    /// The content of the window.
    private let host: NSHostingView<MainWindow>

    init() throws {
        test = try TestSession()
        window = WindowState(clock: clock)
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
        try await clock.go(on: .milliseconds(250))
        #expect(window.bar.figures?.week.name.title == "Week 4")
        #expect(window.bar.figures?.today?.isAhead == false)
    }

    // The system lays the whole bar out anew for each name, which is too slow for each picture.
    @Test
    func `while weeks race past, the bar keeps its week and names the one that stays`()
        async throws
    {
        await test.follow()
        try await draw()
        for _ in 1...3 {
            test.session.take(.move(1))
            test.rest()
            try await draw()
            try await clock.go(on: .milliseconds(200))
            #expect(window.bar.figures?.week.name.title == "This week")
        }
        try await clock.go(on: .milliseconds(50))
        #expect(window.bar.figures?.week.name.title == "Week 5")
    }

    // Without access there are no columns to wait for: the page is there at once.
    @Test(arguments: [CalendarAccess.granted, .denied])
    func `the bar has the notices, with access and without it`(
        access: CalendarAccess
    ) async throws {
        let later = try SettingsDocument.later()
        let told = try TestSession(access: access) { $0 = $0.merged(with: later) }
        let state = WindowState(clock: ContinuousClock())
        let view = NSHostingView(rootView: MainWindow(session: told.session, window: state))
        view.frame = CGRect(x: 0, y: 0, width: 440, height: 860)
        if access == .granted { await told.follow() }
        view.layoutSubtreeIfNeeded()
        try await Task.sleep(for: .milliseconds(20))
        view.layoutSubtreeIfNeeded()
        #expect(state.notices.map(\.id) == [.updateNeeded])
    }

    @Test
    func `nothing is said at the foot of a window with a bar`() {
        let box = CGRect(x: 60, y: 800, width: 320, height: 48)
        let foot = FootNotices(notices: [.holidaysOpen], box: box) { tap in
            Issue.record("Nobody has asked for \(tap).")
        }
        let onPhone = Drawing(of: foot, on: .white, width: 440, height: 860)
        #expect(onPhone.isPainted(in: box))
        let onMac = foot.environment(window.bar)
        #expect(!Drawing(of: onMac, on: .white, width: 440, height: 860).isPainted(in: box))
    }

    @Test
    func `the buttons at the foot are not there in a window with a bar`() async throws {
        await test.follow()
        test.finish(.move(2))
        let controls = HomeControls(figures: try test.figures()) { tap in
            Issue.record("Nobody has asked for \(tap).")
        }
        let onPhone = Drawing(of: controls, on: .white, width: 440, height: 860)
        #expect(onPhone.isPainted(from: 0, to: 440))
        let onMac = controls.environment(window.bar)
        let drawing = Drawing(of: onMac, on: .white, width: 440, height: 860)
        #expect(!drawing.isPainted(from: 0, to: 440))
    }

    @Test
    func `the menus know where the person is, from the start and after a step`() async throws {
        try await draw()
        #expect(window.place == test.session.screen.place)
        test.finish(.tap(.hours(.year)))
        try await draw()
        #expect(window.place == test.session.screen.place && window.place?.unit == .year)
        #expect(window.strip == test.session.strip && window.strip?.nextName == "Next Year")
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
