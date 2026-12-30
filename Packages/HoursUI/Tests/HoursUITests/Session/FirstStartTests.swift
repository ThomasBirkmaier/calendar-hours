import HoursCore
import HoursDevice
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("The first start in a session", .timeLimit(.minutes(1)))
struct FirstStartTests {
    private let test: TestSession

    init() throws {
        test = try TestSession(asFirstStart: ())
    }

    /// Reads the calendars and waits for the figures by what the app proposes.
    private func read() async {
        await test.follow { $0.figures(at: $0.restsFrom)?.year.hours.actual.content != nil }
        test.rest()
    }

    @Test
    func `[SR-c4042eaec089/AK-js7f] the settings open with a proposal`() async {
        await read()
        #expect(test.page?.introduction != nil)
        #expect(test.session.desk.shown.isProposal)
        #expect(test.session.desk.store.document == SettingsDocument())
    }

    @Test
    func `the invented calendars can be found as well`() async throws {
        let source = InventedSource(today: .wednesday)
        let first = try TestSession(source: source) { $0 = SettingsDocument() }
        await first.follow { $0.figures(at: $0.restsFrom)?.year.hours.actual.content != nil }
        first.rest()
        let words = try #require(first.page).sentences.flatMap(\.words).map(\.spoken)
        #expect(words.first == "Work is in Office")
        #expect(words.contains("Commutes are in Commute"))
    }

    @Test
    func `[SR-8ac6055709a2/AK-mg9n] the figures follow an answer that is not stored`() async throws
    {
        await read()
        guard case .calendars(let page) = try test.ask(.calendars(.work)) else {
            Issue.record("The question for the work calendar is not open.")
            return
        }
        let work = try #require(page.choices.content?.first { $0.state == .chosen })
        test.set(work.change)
        #expect(test.session.desk.shown.isProposal)
        await test.until { $0.figures(at: $0.restsFrom)?.year.hours.actual.content == nil }
        #expect(test.session.desk.store.document == SettingsDocument())
    }

    @Test
    func `“Start” asks for the holidays, then sets the proposal and closes the settings`()
        async throws
    {
        await read()
        let hours = test.hoursOfYear
        try test.press(test.figures().settings)
        test.rest()
        #expect(test.session.desk.shown.isProposal)
        #expect(test.session.desk.store.document == SettingsDocument())
        guard case .titles = test.page?.question else {
            Issue.record("The titles of the holidays are not open.")
            return
        }
        try test.press(test.figures().settings)
        test.rest()
        #expect(test.page == nil)
        #expect(!test.session.desk.shown.isProposal)
        #expect(test.session.model.proposal == nil)
        #expect(!test.session.desk.store.document.assignedCalendars.isEmpty)
        await test.until { $0.model.reading?.cause == nil }
        #expect(test.hoursOfYear == hours)
    }

    @Test
    func `the settings of another device take the place of a proposal`() async throws {
        await read()
        let delivered = try EvenSource.settings(today: .wednesday)
        try test.session.desk.store.change { $0 = delivered }
        await test.until { !$0.desk.shown.isProposal }
        #expect(test.session.desk.shown.document == delivered)
        #expect(test.session.model.proposal == nil)
        #expect(test.page?.introduction == nil)
    }

    @Test
    func `leaving the settings sets nothing and keeps the answers`() async throws {
        await read()
        guard case .calendars(let page) = try test.ask(.calendars(.vacation)) else {
            Issue.record("The question for the vacation calendar is not open.")
            return
        }
        let vacation = try #require(page.choices.content?.first { $0.state == .chosen })
        test.set(vacation.change)
        let answered = test.session.desk.shown.document
        test.finish(.back)
        test.finish(.back)
        #expect(test.page == nil)
        #expect(test.session.desk.store.document == SettingsDocument())
        test.finish(.tap(.settings(nil)))
        #expect(test.session.desk.shown.document == answered)
    }

    @Test
    func `[SR-12ff0158f242/AK-xf5y] an end before “Start” leaves nothing set`() async {
        await read()
        #expect(test.session.desk.shown.isProposal)
        let next = SettingsStore(device: test.places[0], account: test.places[1])
        #expect(next.document.assignedCalendars.isEmpty && next.document == SettingsDocument())
    }
}
