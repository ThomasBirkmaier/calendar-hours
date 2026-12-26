import HoursCore
import Testing

@testable import HoursScreen

struct RateSplitTests {
    private var scenario = Scenario()

    private var week: Period { Period(.week, containing: scenario.today) }
    private var split: RateSplit? { split(scenario.facts) }

    /// Returns the split of a week by what is known, by default of this week, while its rate is
    /// open.
    private func split(_ facts: Facts, of week: Period? = nil) -> RateSplit? {
        let name = facts.name(of: week ?? self.week, .british)
        return RateSplit(of: name, scenario.state(.attendance(.week)), facts, .british)
    }

    @Test
    mutating func `a rate says how many days there are of each kind`() {
        scenario.addOrdinaryDays(week.days)
        #expect(split?.text == .known("3 on site, 2 home"))
        #expect(split?.spoken == "This week, 12 to 18 October: 3 on site, 2 home")
        scenario.addAllDay("Hiking", on: week.days.lowerBound...week.days.lowerBound)
        #expect(split?.text == .known("3 on site, 1 home, 1 off"))
        #expect(split?.shortText == .known("3 site, 1 home, 1 off"))
        #expect(split?.shortestText == .known("4 of 5 days"))
    }

    @Test
    mutating func `a period without a recorded day says whether one can still come`() {
        #expect(split?.text == .known("No days yet"))
        #expect(split?.shortText == split?.text && split?.shortestText == split?.text)
        #expect(split?.spoken == "This week, 12 to 18 October: no days yet")
        let period = week
        scenario.today = Day(19, 10, 2_026)
        #expect(split(scenario.facts, of: period)?.text == .known("No recorded days"))
    }

    @Test
    mutating func `a missing calendar withholds the split, because it could make days off`() {
        scenario.addOrdinaryDays(week.days)
        scenario.removeCalendar(Scenario.vacation)
        #expect(split?.text.content == nil && split?.shortText.content == nil)
        let cause = "Vacation calendar missing: Vacation"
        #expect(split?.spoken == "This week, 12 to 18 October: \(cause)")
    }

    @Test(
        arguments: [
            (nil, false), (.hours(.month), false), (.settings(nil), false),
            (.attendance(.year), true),
            (.remaining, true),
        ] as [(Place.Open?, Bool)]
    )
    func `it stands beside every rate as long as one of them is open`(
        open: Place.Open?,
        isThere: Bool,
    ) {
        #expect((scenario.week(beside: open).onSite?.split != nil) == isThere)
        #expect((scenario.row(.year, beside: open).onSite?.split != nil) == isThere)
    }

    @Test
    func `before the first reading only the name is spoken`() {
        let unread = split(scenario.unread)
        #expect(unread?.text == .waiting && unread?.spoken == "This week, 12 to 18 October")
    }
}
