import HoursCore
import Testing

@testable import HoursScreen

struct ShareSplitTests {
    private var scenario = Scenario()

    private var week: Period { Period(.week, containing: scenario.today) }
    private var split: ShareSplit { split(scenario.facts) }

    /// Returns the split of this week by what is known.
    private func split(_ facts: Facts) -> ShareSplit {
        let name = PeriodName(week, today: scenario.today, format: Formats.british.dates)
        return ShareSplit(of: week, name, facts, .british)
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
    func `a period without a recorded day has no days yet`() {
        #expect(split.text == .known("No days yet") && split.shortText == split.text)
    }

    @Test
    mutating func `a missing calendar withholds the split, because it could make days off`() {
        scenario.addOrdinaryDays(week.days)
        scenario.removeCalendar(Scenario.vacation)
        #expect(split.text.content == nil && split.shortText.content == nil)
        #expect(split.spoken == "This week, 12 to 18 October: Vacation calendar missing")
    }

    @Test
    func `before the first reading only the name is spoken`() {
        let unread = split(Facts(nil, at: scenario.moment))
        #expect(unread.text == .waiting && unread.spoken == "This week, 12 to 18 October")
    }
}
