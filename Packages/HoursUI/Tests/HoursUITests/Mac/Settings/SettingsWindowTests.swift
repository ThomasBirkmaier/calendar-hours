import HoursCore
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("The settings in a window of their own", .timeLimit(.minutes(1)))
struct SettingsWindowTests {
    private let host: SettingsHost

    private var session: Session { host.test.session }

    init() async throws {
        host = SettingsHost(try TestSession())
        await host.test.follow()
        try await host.draw()
    }

    @Test
    func `they are open as long as their window is, and cover nothing`() throws {
        // The window has opened them by itself.
        #expect(session.screen.place.beside == .settings(nil))
        #expect(session.screen.place.open == nil)
        let sentences = try #require(host.page?.sentences.count)
        #expect(host.height == 8 + 40 * Double(sentences) + 36 + 20)
    }

    @Test
    func `after the deletion the sentences stand until the window is gone`() async throws {
        let plain = host.height
        session.deleteSettings()
        while host.page != nil { try await host.draw() }
        try await host.draw()
        #expect(session.screen.place.beside == nil && host.height == plain)
    }

    @Test
    func `a question makes the window higher, and lower again when it closes`() async throws {
        let plain = host.height
        session.take(.tap(.settings(.targets)))
        try await host.draw()
        #expect(host.page?.question != nil)
        // The first target, the word that adds another one, and the line between them.
        try await host.wait(for: plain + 4 + 38 + 1 + 38 + 14)
        session.take(.tap(.settings(.targets)))
        try await host.wait(for: plain)
        #expect(host.page?.question == nil)
    }
}
