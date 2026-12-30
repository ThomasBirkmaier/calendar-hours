import HoursCore
import Testing

@testable import HoursScreen

/// What VoiceOver speaks about the days of the opened week.
struct DayVoiceTests {
    private var scenario = Scenario()

    init() {
        scenario.today = Day(20, 1, 2_027)
    }

    @Test
    mutating func `[SR-c7b9b036cd57/AK-tfvm] a day is spoken with its hours and events`() {
        let monday = Day(11, 1, 2_027)
        scenario.addCommute(on: monday)
        scenario.add("Project work", on: monday, at(8)..<at(12))
        #expect(
            scenario.days(of: monday).first?.spoken
                == "Monday, 11 January: 4 hours, on site, Train from 07:15 to 08:00 as a "
                + "commute, Project work from 08:00 to 12:00"
        )
    }

    @Test
    mutating func `[SR-c7b9b036cd57/AK-r4hm] a holiday is spoken with its title`() {
        let goodFriday = Day(26, 3, 2_027)
        scenario.select("Good Friday", in: .holidays)
        scenario.addAllDay("Good Friday", on: goodFriday...goodFriday, in: Scenario.holidays)
        #expect(
            scenario.days(of: goodFriday).last?.spoken == "Friday, 26 March: Holiday, Good Friday"
        )
    }

    @Test
    mutating func `[SR-9ff76a83f7a6/AK-gx0r] a vacation is spoken with its title`() {
        let wednesday = Day(20, 1, 2_027)
        scenario.addAllDay("Hiking", on: wednesday...wednesday)
        #expect(scenario.days()[2].spoken == "Wednesday, 20 January: Vacation, Hiking")
    }
}
