import HoursCore
import Testing

@testable import HoursScreen

struct RateSplitTests {
    private var scenario = Scenario()

    private var week: Period { Period(.week, containing: scenario.today) }
    private var split: RateSplit { split(scenario.facts) }

    /// Returns the split of this week by what is known.
    private func split(_ facts: Facts) -> RateSplit {
        RateSplit(of: facts.name(of: week, .british), facts, .british)
    }

    @Test
    mutating func `a rate says how many days there are of each kind`() {
        scenario.addOrdinaryDays(week.days)
        #expect(split.text == .known("3 on site, 2 home"))
        #expect(split.spoken == "This week, 12 to 18 October: 3 on site, 2 home")
        scenario.addAllDay("Hiking", on: week.days.lowerBound...week.days.lowerBound)
        #expect(split.text == .known("3 on site, 1 home, 1 off"))
        #expect(split.shortText == .known("3 site, 1 home, 1 off"))
    }

    @Test
    mutating func `a period without a recorded day says whether one can still come`() {
        #expect(split.text == .known("No days yet") && split.shortText == split.text)
        #expect(split.spoken == "This week, 12 to 18 October: no days yet")
        let period = week
        scenario.today = Day(19, 10, 2_026)
        let name = scenario.facts.name(of: period, .british)
        #expect(RateSplit(of: name, scenario.facts, .british).text == .known("No recorded days"))
    }

    @Test
    mutating func `a missing calendar withholds the split, because it could make days off`() {
        scenario.addOrdinaryDays(week.days)
        scenario.removeCalendar(Scenario.vacation)
        #expect(split.text.content == nil && split.shortText.content == nil)
        #expect(split.spoken == "This week, 12 to 18 October: Calendar missing: Vacation")
    }

    @Test
    func `before the first reading only the name is spoken`() {
        let unread = split(Facts(nil, at: scenario.moment))
        #expect(unread.text == .waiting && unread.spoken == "This week, 12 to 18 October")
    }
}
