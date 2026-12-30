import HoursCore
import Testing

@testable import HoursScreen

/// What stands above the open settings of an iPhone.
struct SettingsOnPhoneTests {
    private static let settings = Step.tap(.settings(nil))

    private var scenario = Scenario()

    @Test
    mutating func `[SR-8cd854aef6d3/AK-z70z] the figures stay above the settings`() throws {
        scenario.addOrdinaryDays(Period(.week, containing: scenario.today).days)
        let home = scenario.home(after: [Self.settings])
        #expect(home.settings != nil)
        let page = try #require(home.figures)
        let hours = [page.week.hours, page.month.hours, page.year.hours]
        #expect(hours.map(\.actual) == Array(repeating: .known("37.5"), count: 3))
    }
}
