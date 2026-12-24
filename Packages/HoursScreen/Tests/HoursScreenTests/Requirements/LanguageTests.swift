import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The language of the app on a device that is set to another one.
struct LanguageTests {
    private static let opened: [Place.Open?] =
        [nil, .remaining, .settings(nil), .settings(.targets), .settings(.goal)]
        + CalendarRole.allCases.map { .settings(.calendars($0)) }
        + TitleList.allCases.map { .settings(.titles($0)) }
        + Period.Unit.allCases.flatMap { unit in
            [.hours(unit), .attendance(unit), .others(unit), .other(CalendarID("Training"), unit)]
        }

    private var scenario = Scenario()

    init() throws {
        try scenario.setTarget(37, 30)
        try scenario.setTarget(36, 30, from: Month(7, of: 2_026))
        scenario.setGoal(60)
        scenario.addOrdinaryDays(Day(1, 9, 2_026)...Day(14, 10, 2_026))
        scenario.addAllDay("Hiking", on: Day(15, 10, 2_026)...Day(15, 10, 2_026))
        scenario.addAllDay("Sick", on: Day(7, 9, 2_026)...Day(7, 9, 2_026), in: Scenario.work)
        let holiday = Day(5, 10, 2_026)
        scenario.addAllDay("Harvest", on: holiday...holiday, in: Scenario.holidays)
        scenario.addOther("Training", 18..<20, on: scenario.today)
    }

    /// Returns all texts in a value, with a sign in the place of each number.
    private func texts(in value: Any) -> [String] {
        if let text = value as? String {
            return [text.replacing(/[0-9][0-9.,]*/, with: "#")]
        }
        return Mirror(reflecting: value).children.flatMap { texts(in: $0.value) }
    }

    @Test(arguments: opened)
    func `[SR-9fb78da611a2/AK-m4fp] on a German device only the numbers are German`(
        open: Place.Open?
    ) {
        let way = [open.map(Step.tap), .day(scenario.today), .rules]
        #expect(scenario.home(after: way, .german) != scenario.home(after: way, .british))
        for steps in [way, [way[0], .move(-1)]] {
            let german = scenario.home(after: steps, .german)
            let british = scenario.home(after: steps, .british)
            #expect(texts(in: german) == texts(in: british))
            #expect(texts(in: SpokenHome(german)) == texts(in: SpokenHome(british)))
        }
    }
}
