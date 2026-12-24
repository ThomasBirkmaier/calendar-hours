import HoursCore
import Testing

@Suite("Treat sick days as days off")
struct SickDayTests {
    private var scenario = Scenario()

    private var target: String? {
        get throws { try scenario.shows(.week, of: .monday).target }
    }

    init() throws {
        try scenario.setTarget(40, from: .january2027)
        scenario.select("Sick", in: .sickness)
    }

    @Test
    mutating func `[SR-42e691be245c/AK-nth7] a sick day is off`() throws {
        scenario.addAllDay("Sick", on: .wednesday ... .wednesday, in: Scenario.work)
        #expect(try target == "32.0")
    }

    @Test
    mutating func `[SR-42e691be245c/AK-k0td] only the weekdays of a sickness count`() throws {
        scenario.addAllDay("Sick", on: .thursday ... .sunday, in: Scenario.work)
        #expect(try target == "24.0")
    }

    @Test
    mutating func `[SR-42e691be245c/AK-yp1b] another title is no sickness`() throws {
        scenario.addAllDay("Trade fair", on: .wednesday ... .wednesday, in: Scenario.work)
        #expect(try target == "40.0")
    }

    @Test
    mutating func `[SR-42e691be245c/AK-wnys] a timed event is no sick day`() throws {
        scenario.add("Sick", on: .wednesday, at(8)..<at(12))
        #expect(try target == "40.0")
    }

    @Test
    mutating func `[SR-42e691be245c/AK-xjth] a sick day in the vacation counts once`() throws {
        scenario.addAllDay("Sick", on: .wednesday ... .wednesday, in: Scenario.work)
        scenario.addAllDay("Away", on: .wednesday ... .wednesday)
        #expect(try target == "32.0")
    }

    @Test
    mutating func `[SR-42e691be245c/AK-vyn4] upper and lower case make no difference`() throws {
        scenario.addAllDay("sick", on: .wednesday ... .wednesday, in: Scenario.work)
        #expect(try target == "32.0")
    }
}
