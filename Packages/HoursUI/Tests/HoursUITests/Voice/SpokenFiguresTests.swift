import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("What VoiceOver says about the figures")
struct SpokenFiguresTests {
    /// The same sentences stand in the UI test of the home screen.
    private static let sentences = [
        "This week, 11 to 17 January: actual 41.3 hours, target 40 hours",
        "This week, 11 to 17 January: 60 percent on site",
        "January: actual 82.5 hours, target 120 hours, target up to today 64 hours",
        "January: 75 percent on site, 1 more day on site needed",
        "2027: actual 82.5 hours, target 2,040 hours, target up to today 64 hours",
        "2027: 75 percent on site",
    ]

    @Test
    func `the six figures are spoken as whole sentences`() async throws {
        let test = try TestSession()
        await test.follow()
        let stops = test.stops()
        #expect(stops.prefix(6).map(\.element.spoken) == Self.sentences)
        #expect(stops.prefix(6).allSatisfy { $0.element.disclosure == .closed })
        #expect(try test.boxes().count == Self.sentences.count)
    }

    @Test
    func `the days on site of each period are spoken once`() async throws {
        let test = try TestSession()
        await test.follow()
        let spoken = test.stops().map(\.element.spoken).filter { $0.contains("on site") }
        #expect(spoken == [Self.sentences[1], Self.sentences[3], Self.sentences[5]])
    }
}
