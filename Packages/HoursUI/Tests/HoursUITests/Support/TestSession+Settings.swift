import HoursCore
import HoursDevice
import HoursScreen
import Testing

@testable import HoursUI

extension TestSession {
    /// What the settings say, as long as they are open.
    var page: SettingsPage? {
        guard case .settings(let page) = session.figures(at: clock.now)?.opened else { return nil }
        return page
    }
    /// The hours of the year as the figures have them, or nil when they have none.
    var hoursOfYear: String? { session.figures(at: clock.now)?.year.hours.actual.content }

    /// Creates a session that nobody has set anything in, as at the first start.
    convenience init(asFirstStart _: Void) throws {
        try self.init { $0 = SettingsDocument() }
    }

    /// Opens a question of the settings and returns its choices.
    func ask(_ question: Place.Question) throws -> QuestionPage {
        finish(.tap(.settings(question)))
        return try #require(page?.question)
    }

    /// Does what a button asks for.
    func press(_ button: TapText) throws {
        session.take(try #require(button.tap)) { Issue.record("Nothing else has to be opened.") }
    }

    /// Gives the commute calendar its role or takes it away, and waits until the screen follows.
    func countDaysOnSite(_ isCounted: Bool) async throws {
        try session.desk.store.change { $0.countDaysOnSite(isCounted) }
        await until { $0.screen.place.countsDaysOnSite == isCounted }
    }

    /// Changes a setting.
    func set(_ change: SettingsChange) {
        session.take(change)
    }
}
