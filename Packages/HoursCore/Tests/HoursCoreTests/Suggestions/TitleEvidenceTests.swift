import HoursCore
import Testing

/// What the events say about their titles, on Wednesday, 13 January 2027.
struct TitleEvidenceTests {
    private var scenario = Scenario()

    private func evidence(for list: TitleList) -> [TitleEvidence] {
        TitleEvidence.all(
            for: list,
            in: scenario.events,
            rules: scenario.rules,
            today: .wednesday,
        )
    }

    @Test
    mutating func `a sick title for more weekdays comes first, others follow the alphabet`() {
        scenario.addAllDay("Fair", on: .monday ... .monday, in: Scenario.work)
        scenario.addAllDay("Sick", on: .tuesday ... .wednesday, in: Scenario.work)
        scenario.addAllDay("Move", on: .saturday ... .sunday, in: Scenario.work)
        scenario.select("Former title", in: .sickness)
        let order = ["Sick", "Fair", "Former title", "Move"]
        #expect(evidence(for: .sickness).map(\.option.title.text) == order)
        scenario.select("Move", in: .sickness)
        #expect(evidence(for: .sickness).map(\.option.title.text) == order)
    }

    @Test
    mutating func `events of other years change neither the figures nor the order`() {
        scenario.addAllDay("Sick", on: .monday ... .tuesday, in: Scenario.work)
        scenario.addAllDay("Fair", on: .wednesday ... .wednesday, in: Scenario.work)
        let expected = evidence(for: .sickness)
        #expect(expected.map(\.weekdays.count) == [2, 1])
        for day in [Day.newYearsEve, Day(3, in: Month(1, of: 2_028)), .newYearsEve] {
            scenario.addAllDay("Fair", on: day...day, in: Scenario.work)
        }
        #expect(evidence(for: .sickness) == expected)
        scenario.addAllDay("Move", on: .newYearsEve ... .newYearsEve, in: Scenario.work)
        let others = evidence(for: .sickness)
        #expect(others.map(\.option.title.text) == ["Sick", "Fair", "Move"])
        #expect(others.last?.days.isEmpty == true)
    }

    @Test
    mutating func `days are those of this year, each one once and the first one first`() {
        scenario.addAllDay("Sick", on: .friday ... .sunday, in: Scenario.work)
        scenario.addAllDay("sick", on: .monday ... .monday, in: Scenario.work)
        scenario.addAllDay("Sick", on: .monday ... .monday, in: Scenario.work)
        scenario.addAllDay("Sick", on: .newYearsEve ... .newYearsEve, in: Scenario.work)
        let sick = evidence(for: .sickness).first
        #expect(sick?.days == [.monday, .friday, .saturday, .sunday])
        #expect(sick?.weekdays.count == 2)
    }

    @Test
    mutating func `holidays come in the order of the year, those of other years last`() {
        let holidays = Scenario.holidays
        scenario.addAllDay("Reformation Day", on: .friday ... .friday, in: holidays)
        scenario.addAllDay("Boxing Day", on: .newYearsEve ... .newYearsEve, in: holidays)
        scenario.addAllDay("New Year", on: .newYear ... .newYear, in: holidays)
        scenario.addAllDay("Bank Holiday", on: .friday ... .friday, in: holidays)
        #expect(
            evidence(for: .holidays).map(\.option.title.text)
                == ["New Year", "Bank Holiday", "Reformation Day", "Boxing Day"]
        )
    }

    @Test
    mutating func `selected titles take each weekday off once`() {
        for title in ["Good Friday", "Karfreitag", "Carnival Monday"] {
            scenario.addAllDay(title, on: .friday ... .friday, in: Scenario.holidays)
        }
        scenario.addAllDay("Boxing Day", on: .saturday ... .saturday, in: Scenario.holidays)
        #expect(TitleEvidence.daysOff(by: evidence(for: .holidays)) == 0)
        for title in ["Good Friday", "Karfreitag", "Boxing Day"] {
            scenario.select(title, in: .holidays)
        }
        #expect(TitleEvidence.daysOff(by: evidence(for: .holidays)) == 1)
    }

    @Test
    mutating func `a selected title without events has no days`() {
        scenario.select("Former title", in: .sickness)
        let former = evidence(for: .sickness).first
        #expect(former?.option.isSelected == true && former?.days.isEmpty == true)
    }
}
