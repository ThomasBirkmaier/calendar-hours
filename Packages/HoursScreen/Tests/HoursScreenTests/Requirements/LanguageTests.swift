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

    /// Checks that two values have the same texts with a sign in the place of each number.
    ///
    /// A region also says whether a space stands between a number and its percent sign.
    private func expectSameWords(_ own: Any, _ other: Any) {
        let (texts, others) = (texts(in: own), texts(in: other))
        #expect(!texts.isEmpty && texts.count == others.count)
        for (text, words) in zip(texts, others) where text != words {
            let numbers = /[0-9](?:[0-9.,]*[0-9])?(?:\u{A0}?%)?/
            #expect(text.replacing(numbers, with: "#") == words.replacing(numbers, with: "#"))
        }
    }

    @Test(arguments: opened)
    func `[SR-9fb78da611a2/AK-m4fp] on a German device only the numbers are German`(
        open: Place.Open?
    ) {
        let tap = open.map(Step.tap)
        for steps in [[tap, .day(scenario.today), .rules], [tap, .move(-1)]] {
            let german = scenario.home(after: steps, .german)
            let british = scenario.home(after: steps, .british)
            // A year without any event has no numbers.
            #expect(german != british || steps.last == .move(-1))
            expectSameWords(german, british)
            expectSameWords(SpokenHome(german), SpokenHome(british))
        }
    }
}
