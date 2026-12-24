import HoursCore
import Testing

@Suite("Treat sick days as days off")
struct SickDayTests {
    private var scenario = Scenario()

    private var target: String? {
        scenario.shows(.week, of: .monday).target
    }

    init() throws {
        try scenario.setTarget(40, from: .january2027)
        scenario.rules.sickTitles = [EventTitle("Sick")]
    }

    @Test
    mutating func `[SR-42e691be245c/AK-nth7] a sick day is off`() {
        scenario.addAllDay("Sick", on: .wednesday ... .wednesday, in: Scenario.work)
        #expect(target == "32.0")
    }

    @Test
    mutating func `[SR-42e691be245c/AK-k0td] only the weekdays of a sickness count`() {
        scenario.addAllDay("Sick", on: .thursday ... .sunday, in: Scenario.work)
        #expect(target == "24.0")
    }

    @Test
    mutating func `[SR-42e691be245c/AK-yp1b] another title is no sickness`() {
        scenario.addAllDay("Trade fair", on: .wednesday ... .wednesday, in: Scenario.work)
        #expect(target == "40.0")
    }

    @Test
    mutating func `[SR-42e691be245c/AK-wnys] a timed event is no sick day`() {
        scenario.add("Sick", on: .wednesday, at(8)..<at(12))
        #expect(target == "40.0")
    }

    @Test
    mutating func `[SR-42e691be245c/AK-xjth] a sick day in the vacation counts once`() {
        scenario.addAllDay("Sick", on: .wednesday ... .wednesday, in: Scenario.work)
        scenario.addAllDay("Away", on: .wednesday ... .wednesday)
        #expect(target == "32.0")
    }
}
