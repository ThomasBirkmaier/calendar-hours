import HoursCore
import Testing

@Suite("Treat vacation days as days off")
struct VacationTests {
    private var scenario = Scenario()

    private var target: String? {
        get throws { try scenario.shows(.week, of: .monday).target }
    }

    init() throws {
        try scenario.setTarget(40, from: .january2027)
    }

    @Test
    func `[SR-7c0d5e8a6b35/AK-zg3v] [SR-1f5b1473ecb8/AK-bn7v] without a day off all of it applies`()
        throws
    {
        #expect(try target == "40")
    }

    @Test
    mutating func `[SR-7c0d5e8a6b35/AK-tnc7] [SR-e9898155b788/AK-k9zz] a day off takes a fifth`()
        throws
    {
        scenario.addAllDay("Away", on: .wednesday ... .wednesday)
        #expect(try target == "32")
    }

    @Test
    mutating func `[SR-7c0d5e8a6b35/AK-v461] work on a day off does not raise the target`() throws {
        scenario.addAllDay("Away", on: .wednesday ... .wednesday)
        scenario.addWork(on: [.wednesday])
        #expect(try target == "32")
    }

    @Test
    mutating func `[SR-7c0d5e8a6b35/AK-pq49] work on a Saturday does not raise the target`()
        throws
    {
        scenario.addWork(on: [.saturday])
        #expect(try target == "40")
    }

    @Test
    mutating func `[SR-7c0d5e8a6b35/AK-jh3b] five days off leave nothing`() throws {
        scenario.addAllDay("Away", on: .monday ... .friday)
        scenario.addWork(on: [.saturday])
        #expect(try target == "0")
    }

    @Test
    mutating func `[SR-e9898155b788/AK-w1nj] only the weekdays of a vacation count`() throws {
        scenario.addAllDay("Away", on: .thursday ... .sunday)
        #expect(try target == "24")
    }

    @Test
    mutating func `[SR-e9898155b788/AK-jvx7] two events on a day count once`() throws {
        scenario.addAllDay("Away", on: .wednesday ... .wednesday)
        scenario.addAllDay("Hiking", on: .wednesday ... .wednesday)
        #expect(try target == "32")
    }

    @Test
    mutating func `[SR-e9898155b788/AK-r8rz] a Saturday does not count`() throws {
        scenario.addAllDay("Away", on: .saturday ... .saturday)
        #expect(try target == "40")
    }

    @Test
    mutating func `[SR-e9898155b788/AK-j3fx] a timed event is no day off`() throws {
        scenario.add("Away", on: .wednesday, at(8)..<at(12), in: Scenario.vacation)
        #expect(try target == "40")
    }

    @Test
    mutating func `[SR-e9898155b788/AK-y2s3] another calendar holds no vacation`() throws {
        scenario.addAllDay("Away", on: .wednesday ... .wednesday, in: Scenario.training)
        #expect(try target == "40")
    }
}
