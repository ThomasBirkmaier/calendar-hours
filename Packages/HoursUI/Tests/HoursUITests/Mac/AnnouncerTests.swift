import Testing

@testable import HoursUI

@Suite("What VoiceOver says by itself in a window")
struct AnnouncerTests {
    private var announcer = Announcer()

    @Test
    mutating func `everything is said once, in its order`() {
        #expect(announcer.news(in: ["two", "one"], isAll: true) == ["two", "one"])
        #expect(announcer.news(in: ["two", "one"], isAll: true).isEmpty)
        #expect(announcer.news(in: ["two", "three", "one"], isAll: true) == ["three"])
    }

    @Test
    mutating func `nothing is said again after a way through other weeks or the settings`() {
        #expect(announcer.news(in: ["one"], isAll: true) == ["one"])
        #expect(announcer.news(in: [], isAll: false).isEmpty)
        #expect(announcer.news(in: ["two"], isAll: false) == ["two"])
        #expect(announcer.news(in: ["one", "two"], isAll: true).isEmpty)
    }

    @Test
    mutating func `a reason that has gone is news when it comes again`() {
        #expect(announcer.news(in: ["one"], isAll: true) == ["one"])
        #expect(announcer.news(in: [], isAll: true).isEmpty)
        #expect(announcer.news(in: ["one"], isAll: true) == ["one"])
    }
}
