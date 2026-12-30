import HoursCore
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("What a tap on some words does", .timeLimit(.minutes(1)))
struct SessionTapTests {
    @Test
    func `the words without access lead to the settings of the system`() async throws {
        let test = try TestSession(access: .denied)
        await test.follow { $0.missingAccess != nil }
        let tap = try #require(test.session.missingAccess?.cause.button.tap)
        #expect(tap == .systemSettings)
        await confirmation { opens in
            test.session.take(tap) { opens() }
        }
    }

    @Test
    func `the privacy policy is opened from the settings and without access`() async throws {
        let test = try TestSession()
        await test.follow()
        test.finish(.tap(.settings(nil)))
        let denied = try TestSession(access: .denied)
        for (session, links) in [
            (test.session, test.page?.links),
            (denied.session, denied.session.missingAccess?.links),
        ] {
            let tap = try #require(links?.first?.tap)
            #expect(tap == .privacyPolicy)
            await confirmation { opens in
                session.take(tap) { opens() }
            }
        }
        #expect(test.page != nil)
    }

    @Test
    func `[SR-8a9bc32dd819/AK-g08j] the system is asked, and its answer brings figures`()
        async throws
    {
        let test = try TestSession(access: .undecided)
        await test.follow { $0.missingAccess != nil }
        let tap = try #require(test.session.missingAccess?.cause.button.tap)
        #expect(tap == .accessQuestion)
        test.session.take(tap) { Issue.record("Nothing else has to be opened.") }
        await test.until { $0.hasColumns }
        #expect(test.session.missingAccess == nil)
    }

    @Test
    func `a step moves the screen`() throws {
        let test = try TestSession()
        test.session.take(.step(.tap(.hours(.month)))) { Issue.record("A step opens no page.") }
        #expect(test.session.screen.place.open == .hours(.month))
    }

    @Test
    func `one of two fingers that zoom presses no button as it leaves`() throws {
        let test = try TestSession()
        func opensRules() -> Bool {
            test.session.take(.step(.rules)) { Issue.record("The rules open no page.") }
            return test.session.screen.place.showsRules
        }
        test.session.pinch(.begins)
        test.session.pinch(.moves(0.9))
        test.clock.go(on: 1)
        #expect(!opensRules())
        test.session.pinch(.ends)
        test.clock.go(on: 0.2)
        #expect(!opensRules())
        test.clock.go(on: 0.2)
        #expect(opensRules())
    }

    @Test
    func `one of two fingers that zoom turns no page of the list as it leaves`() async throws {
        let test = try TestSession()
        await test.follow()
        test.finish(.tap(.others(.week)))
        test.session.pinch(.begins)
        test.session.pinch(.moves(0.9))
        test.session.turnList()
        test.session.pinch(.ends)
        test.clock.go(on: 0.2)
        test.session.turnList()
        #expect(test.session.screen.turnedPages == 0)
        test.clock.go(on: 0.2)
        test.session.turnList()
        #expect(test.session.screen.turnedPages == 1)
    }

    @Test
    func `a button works at once when the app comes to the front`() throws {
        let test = try TestSession()
        test.session.comes(toFront: false)
        test.session.comes(toFront: true)
        test.session.take(.step(.rules)) { Issue.record("The rules open no page.") }
        #expect(test.session.screen.place.showsRules)
    }

    @Test
    func `[SR-7d55c627a45e/AK-v1b4] whoever comes back with the access finds the hours`()
        async throws
    {
        let source = EvenSource(today: .wednesday, access: .denied)
        let test = try TestSession(source: source)
        await test.follow { $0.missingAccess != nil }
        test.session.comes(toFront: false)
        source.grantAccess()
        test.session.comes(toFront: true)
        await test.until { $0.hasColumns }
        #expect(try test.figures().week.hours.actual.content == "41.3")
        #expect(test.session.missingAccess == nil)
    }
}
