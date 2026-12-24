import HoursCore
import Testing

@testable import HoursScreen

struct WeeksTests {
    @Test
    func `the number of a week leads back to the week`() {
        let first = Weeks.number(of: Day(1, 1, 1_999))
        for (index, day) in (Day(28, 12, 1_998)...Day(31, 12, 2_002)).enumerated() {
            #expect(Weeks.number(of: day) == first + index / 7)
            #expect(Weeks.week(Weeks.number(of: day)) == Period(.week, containing: day))
        }
    }
}
