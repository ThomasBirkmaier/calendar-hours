import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("What leads to the settings beside the figures", .timeLimit(.minutes(1)))
struct SettingsCallTests {
    private let test: TestSession

    private var session: Session { test.session }

    init() async throws {
        test = try TestSession()
        await test.follow()
        WideWindow.sheet.open(test)
    }

    /// Returns the weekly targets that the settings beside the figures ask for.
    private func targets() throws -> TargetsPage {
        let question = try test.figures().settingsBeside?.question
        let page: TargetsPage? = if case .targets(let page) = question { page } else { nil }
        return try #require(page, "The question for the weekly targets is not open.")
    }

    @Test
    func `the menu opens them, and then only brings their window to the front`() {
        session.callSettings(nil)
        #expect(session.screen.place.beside == .settings(nil) && session.settingsCalls == 0)
        session.take(.tap(.settings(.targets)))
        session.callSettings(nil)
        #expect(session.screen.place.beside == .settings(.targets) && session.settingsCalls == 1)
    }

    @Test
    func `a word beside the settings asks its question and never closes it`() {
        let open = OpenURLAction { _ in .discarded }
        let question = Place.Question.calendars(.work)
        let tap = Tap.step(.tap(.settings(question)))
        for calls in 0...2 {
            session.take(tap, opening: open)
            #expect(session.screen.place.beside == .settings(question))
            #expect(session.settingsCalls == calls)
        }
        session.take(.step(.tap(.settings(.goal))), opening: open)
        #expect(session.screen.place.beside == .settings(.goal) && session.settingsCalls == 3)
    }

    @Test
    func `on a phone the same word leads to the settings above the figures`() {
        test.adapt(reducesMotion: false)
        let tap = Tap.step(.tap(.settings(.goal)))
        session.take(tap, opening: OpenURLAction { _ in .discarded })
        #expect(session.screen.place.open == .settings(.goal) && session.settingsCalls == 0)
    }

    @Test
    func `at the first start they propose what the app has found, and Start closes them`()
        async throws
    {
        let first = try TestSession(asFirstStart: ())
        WideWindow.sheet.open(first)
        await first.follow { $0.figures(at: $0.restsFrom)?.year.hours.actual.content != nil }
        first.rest()
        #expect(first.session.screen.place.beside == .settings(nil))
        #expect(first.session.desk.shown.isProposal)
        let figures = try first.figures()
        #expect(figures.settingsBeside?.introduction != nil)
        // The first press only asks which holidays are off, as on a phone.
        try first.press(try #require(figures.start))
        #expect(first.session.screen.place.beside == .settings(.titles(.holidays)))
        #expect(first.session.desk.shown.isProposal)
        try first.press(try #require(try first.figures().start))
        #expect(first.session.screen.place.beside == nil && !first.session.desk.shown.isProposal)
        #expect(try first.figures().start == nil)
    }

    @Test
    func `a removed target comes back by the menu as long as the settings offer it`() throws {
        session.take(.tap(.settings(.targets)))
        try test.press(targets().addition)
        #expect(try targets().rows.count == 2 && session.desk.shown.undo == nil)
        try test.press(try #require(targets().rows.last?.removal))
        #expect(try targets().rows.count == 1)
        session.take(.target(try #require(session.desk.shown.undo)))
        #expect(try targets().rows.count == 2 && session.desk.shown.undo == nil)
    }

    @Test
    func `the menu brings nothing back while the settings are closed`() throws {
        let window = WindowState()
        let items = UndoItems(session: session, window: window)
        session.take(.tap(.settings(.targets)))
        try test.press(targets().addition)
        try test.press(try #require(targets().rows.last?.removal))
        window.place = session.screen.place
        #expect(items.undo != nil)
        session.take(.tap(.settings(nil)))
        window.place = session.screen.place
        #expect(items.undo == nil && session.desk.shown.undo != nil)
    }
}
