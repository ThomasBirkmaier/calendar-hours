import HoursCore
import Testing

@testable import HoursScreen

/// The remaining on-site days that the home screen shows for a month.
///
/// January 2027 has 21 weekdays and February 2027 has 20.
struct PeriodRowRemainingTests {
    private var scenario = Scenario()
    private let january2027 = Month(1, of: 2_027)
    private let february2027 = Month(2, of: 2_027)

    /// What the month of today says about the days that are needed.
    private var remaining: String? { scenario.row(.month).onSite?.remaining?.text }

    init() {
        scenario.setGoal(60)
    }

    @Test
    mutating func `[SR-b0b4788b2c7d/AK-mhjh] days that are needed until the end of the month`() {
        scenario.record(february2027, onSite: 6, atHome: 4)
        #expect(remaining == "6 more days")
        #expect(scenario.row(.month).onSite?.remaining?.step == .tap(.remaining))
    }

    @Test
    mutating func `[SR-b0b4788b2c7d/AK-vhps] a coming month with days off`() {
        scenario.today = Day(31, 12, 2_026)
        scenario.addAllDay("Hiking", on: Day(11, 1, 2_027)...Day(15, 1, 2_027))
        #expect(
            scenario.row(.month, of: january2027.first).onSite?.remaining?.text == "8 more days"
        )
    }

    @Test
    mutating func `[SR-b0b4788b2c7d/AK-j63y] past weekdays without an event do not count`() {
        scenario.record(february2027, onSite: 4, atHome: 4, empty: 2)
        #expect(remaining == "7 more days")
    }

    @Test
    mutating func `[SR-b0b4788b2c7d/AK-fbkr] a goal that is reached needs no text`() {
        scenario.record(february2027, onSite: 9, atHome: 1, empty: 5)
        #expect(remaining == nil && scenario.row(.month).onSite?.goal == 0.6)
    }

    @Test
    mutating func `[SR-b0b4788b2c7d/AK-jhcd] more days can be needed than are left`() {
        scenario.record(february2027, onSite: 9, atHome: 9)
        #expect(remaining == "3 more days")
    }

    @Test
    mutating func `[SR-b0b4788b2c7d/AK-x125] a past month needs nothing more`() {
        scenario.record(january2027, onSite: 1, atHome: 20)
        #expect(remaining == "12 more days")
        scenario.today = february2027.first
        #expect(scenario.row(.month, of: january2027.first).onSite?.remaining == nil)
    }

    @Test
    mutating func `[SR-b0b4788b2c7d/AK-c3sk] without a goal there is nothing to reach`() {
        scenario.setGoal(nil)
        scenario.record(february2027, onSite: 6, atHome: 4)
        #expect(remaining == nil && scenario.row(.month).onSite?.goal == nil)
    }

    @Test
    mutating func `[SR-04466dd7c5a1/AK-p1nj] a goal that is removed leaves no trace`() {
        scenario.record(february2027, onSite: 6, atHome: 4)
        #expect(remaining != nil && scenario.row(.month).onSite?.goal == 0.6)
        scenario.setGoal(nil)
        #expect(remaining == nil && scenario.row(.month).onSite?.goal == nil)
        #expect(scenario.row(.month).onSite?.rate.spoken == "February: 60 percent on site")
    }

    @Test
    mutating func `[SR-b0b4788b2c7d/AK-jkw9] a rate that rounds up to the goal is enough`() {
        scenario.setGoal(67)
        scenario.record(january2027, onSite: 14, atHome: 7)
        #expect(remaining == nil)
        #expect(scenario.row(.month).onSite?.rate.percent == .known("67\u{202F}%"))
    }

    @Test
    mutating func `[SR-b0b4788b2c7d/AK-m2qj] without an open day a day can still be missing`() {
        scenario.record(january2027, onSite: 12, atHome: 9)
        #expect(scenario.today == Day(31, 1, 2_027) && remaining == "1 more day")
    }

    @Test
    mutating func `[SR-b0b4788b2c7d/AK-ycxd] a month without a day that counts needs nothing`() {
        scenario.today = Day(31, 1, 2_027)
        #expect(remaining == nil)
    }
}
