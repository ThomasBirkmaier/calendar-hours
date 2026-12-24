import Testing

@testable import HoursScreen

struct RulesPageTests {
    private let lines = RulesPage().lines

    @Test
    func `[SR-f106c3554061/AK-b97n] days off count as on site`() {
        #expect(
            lines.first { $0.sign == .dayOff }?.text
                == "Vacation, sick days and non-working holidays: less target, count as on site."
        )
    }

    @Test
    func `each sign of the picture is explained once`() {
        #expect(lines.map(\.sign) == [.work, .onSite, .atHome, .dayOff, .today])
        #expect(Set(lines.map(\.text)).count == lines.count)
    }
}
