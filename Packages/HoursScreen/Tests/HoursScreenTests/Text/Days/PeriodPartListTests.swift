import HoursCore
import Testing

@testable import HoursScreen

struct PeriodPartListTests {
    private var scenario = Scenario()
    private let training = CalendarID("Training")

    @Test
    func `the parts of a month are all weeks with one of its days`() {
        let weeks = scenario.parts(of: .hours(.month))
        #expect(
            weeks.map(\.name.title) == ["Week 40", "Week 41", "This week", "Week 43", "Week 44"]
        )
        #expect(weeks.map(\.isSelected) == [false, false, true, false, false])
        #expect(weeks.map(\.isCurrent) == [false, false, true, false, false])
        let first = Weeks.number(of: Day(1, 10, 2_026))
        #expect(weeks.map(\.step) == (0..<5).map { .visit(week: first + $0) })
    }

    @Test
    func `the parts of a year are its months, and each leads to its first week or to today`() {
        let months = scenario.parts(of: .hours(.year), at: Day(9, 2, 2_026))
        #expect(months.map(\.name.title) == Wording.Dates.months)
        #expect(months.map(\.isSelected) == (1...12).map { $0 == 2 })
        #expect(months.map(\.isCurrent) == (1...12).map { $0 == 10 })
        let days = [Day(1, 1, 2_026), Day(9, 2, 2_026), Day(5, 3, 2_026), Day(2, 4, 2_026)]
        #expect(months.prefix(4).map(\.step) == days.map { .visit(week: Weeks.number(of: $0)) })
        #expect(months[9].step == .visit(week: Weeks.number(of: scenario.today)))
    }

    @Test
    func `the way to a month ends in this month, also from within its year`() {
        var screen = Screen.on(scenario.today)
        screen.take(.tap(.hours(.year)), at: start)
        for (index, month) in scenario.parts(of: .hours(.year)).enumerated() {
            screen.take(month.step, at: start)
            #expect(screen.place.period(.month).days == Month(index + 1, of: 2_026).days)
            #expect(screen.place.open == .hours(.year))
        }
    }

    @Test
    mutating func `hours that round to nothing are hours, and no hours are spoken as none`() {
        scenario.add("Project", on: scenario.today, at(9)..<at(9, 10))
        let months = scenario.parts(of: .hours(.year))
        #expect(months[8...9].map(\.value.text) == ["–", "0"])
        #expect(months[8].spoken == "September: actual 0 hours")
    }

    @Test
    mutating func `a week or a month off is spoken as beside its own figure`() {
        scenario.addAllDay("Hiking", on: Period(.week, containing: scenario.today).days)
        scenario.addAllDay("Hiking", on: Month(9, of: 2_026).days)
        let week = scenario.parts(of: .hours(.month))[2]
        #expect(week.spoken == "This week, 12 to 18 October: off" && week.value == .nothing)
        #expect(week.spoken == scenario.week().hours.spoken)
        let month = scenario.parts(of: .hours(.year))[8]
        #expect(month.spoken == "September: off" && month.value == .nothing)
        #expect(month.spoken == scenario.row(.month, of: Day(9, 9, 2_026)).hours.spoken)
    }

    @Test
    mutating func `a week is off in a month when only its days in another one have work`() {
        scenario.addOrdinaryDays(Day(28, 9, 2_026)...Day(30, 9, 2_026))
        scenario.addAllDay("Hiking", on: Day(1, 10, 2_026)...Day(2, 10, 2_026))
        let (september, october) = (Day(30, 9, 2_026), Day(1, 10, 2_026))
        let hours = scenario.parts(of: .hours(.month), at: september).last?.spoken
        #expect(hours == "Week 40, 28 to 30 September: actual 24 hours")
        #expect(
            scenario.parts(of: .hours(.month), at: october)[0].spoken
                == "Week 40, 1 to 4 October: off"
        )
    }

    @Test
    mutating func `a weekend alone is not off, and a single day is spoken as one`() {
        scenario.addAllDay("Hiking", on: Month(10, of: 2_026).days)
        let november = scenario.parts(of: .hours(.month), at: Day(2, 11, 2_026))
        #expect(november[0].spoken == "Week 44, 1 November: actual 0 hours")
    }

    @Test
    mutating func `only a missing work calendar withholds the hours of the parts`() throws {
        scenario.addOrdinaryDays(scenario.today...scenario.today)
        scenario.removeCalendar(Scenario.vacation)
        #expect(scenario.parts(of: .hours(.year))[9].value == .known("8"))
        scenario.removeCalendar(Scenario.work)
        let cause = try #require(scenario.facts.cause?.of(.actualHours))
        #expect(scenario.strip(beside: .hours(.month)) == .withheld(cause))
    }

    @Test
    func `the parts of a period that has not been read are on their way`() {
        let later = Day(1, 1, 2_050)
        let opened: [Place.Open] = [
            .hours(.month), .hours(.year), .attendance(.year), .other(training, .month),
        ]
        #expect(opened.allSatisfy { scenario.strip(beside: $0, at: later) == .waiting })
    }
}
