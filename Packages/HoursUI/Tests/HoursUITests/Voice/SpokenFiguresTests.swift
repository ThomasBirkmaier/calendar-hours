import HoursCore
import HoursDevice
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("What VoiceOver says about the figures")
struct SpokenFiguresTests {
    private static let sentences = [
        "This week, 11 to 17 January: actual 41.3 hours, target 40 hours",
        "This week, 11 to 17 January: 60 percent on site",
        "January: actual 82.5 hours, target 120 hours, target up to today 64 hours",
        "January: 75 percent on site, 1 more day on site needed",
        "2027: actual 82.5 hours, target 2,040 hours, target up to today 64 hours",
        "2027: 75 percent on site",
    ]

    /// Returns the sentences about the figures of the calendars with which the app can start.
    private func sentences(on today: Day) async throws -> [String] {
        let source = InventedSource(today: today)
        let test = try TestSession(on: today, source: source) { settings in
            settings = (try? InventedSource.settings(today: today)) ?? SettingsDocument()
        }
        await test.follow()
        return test.stops().prefix(6).map(\.element.spoken)
    }

    @Test
    func `the UI test of the home screen expects the same sentences`() async throws {
        let expected = [
            "This week, 11 to 17 January: actual 37.5 hours, target 36 hours",
            "This week, 11 to 17 January: 60 percent on site",
            "January: actual 130.8 hours, target 129.6 hours, target up to today 50.4 hours",
            "January: 62 percent on site",
            "2027: actual 167.3 hours, target 1,792.8 hours, target up to today 50.4 hours",
            "2027: 71 percent on site",
        ]
        #expect(try await sentences(on: .wednesday) == expected)
    }

    @Test
    func `the figures of the design are spoken`() async throws {
        let expected = [
            "This week, 12 to 18 October: actual 37.5 hours, target 36 hours",
            "This week, 12 to 18 October: 60 percent on site",
            "October: actual 152.8 hours, target 151.2 hours, target up to today 72 hours",
            "October: 59 percent on site, 1 more day on site needed",
            "2026: actual 1,451.8 hours, target 1,672 hours, target up to today 1,312 hours",
            "2026: 63 percent on site",
        ]
        let today = Day(14, in: Month(10, of: 2_026))
        #expect(try await sentences(on: today) == expected)
    }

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
