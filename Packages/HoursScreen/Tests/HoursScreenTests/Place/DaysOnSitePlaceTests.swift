import HoursCore
import Testing

@testable import HoursScreen

/// What can be open for somebody who does not use days on site.
struct DaysOnSitePlaceTests {
    private static let training = CalendarID("Training")
    private static let today = Day(14, 10, 2_026)
    /// What is known with a commute calendar and without one.
    private static let counting = Facts.none(on: today)
    private static let notCounting = Facts.none(on: today, SettingsDocument())

    @Test(
        arguments: [
            (.attendance(.week), nil), (.attendance(.month), .hours(.month)),
            (.attendance(.year), .hours(.year)), (.remaining, .hours(.month)),
            // These say nothing about days on site.
            (nil, nil), (.hours(.week), .hours(.week)), (.others(.year), .others(.year)),
            (.other(training, .month), .other(training, .month)), (.work(.year), .work(.year)),
            (.settings(.calendars(.commute)), .settings(.calendars(.commute))),
        ] as [PlaceTests.Change]
    )
    func `without days on site no rate is or can be opened`(change: PlaceTests.Change) {
        var ended = Place(today: Self.today, after: [change.from].compactMap(\.self))
        let period = ended.period(ended.unit)
        ended.follow(Self.notCounting)
        #expect(ended.open == change.to && ended.period(ended.unit) == period)
        // Nothing opens again on its own.
        ended.follow(Self.counting)
        #expect(ended.open == change.to)
        var never = Place(today: Self.today, countsDaysOnSite: false)
        if let open = change.from { never.tap(open, today: Self.today) }
        #expect(never.open == change.to)
    }

    @Test
    func `the goal closes when days on site end, but the settings alone say whether it opens`() {
        var ended = Place(today: Self.today, after: [.settings(.goal)])
        ended.follow(Self.notCounting)
        #expect(ended.open == .settings(nil))
        ended.tap(.settings(.goal), today: Self.today)
        #expect(ended.open == .settings(.goal))
        ended.follow(Self.counting)
        #expect(ended.open == .settings(.goal))
    }
}
