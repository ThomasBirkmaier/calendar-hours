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
    func `an open question of the system is asked, and its answer brings the figures`()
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
}
