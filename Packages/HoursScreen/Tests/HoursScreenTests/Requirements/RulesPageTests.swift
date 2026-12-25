import HoursCore
import Testing

@testable import HoursScreen

struct RulesPageTests {
    private var scenario = Scenario()

    private var lines: [RuleLine] { RulesPage(scenario.facts).lines }

    @Test
    func `[SR-f106c3554061/AK-b97n] days off count as on site`() {
        #expect(
            lines.first { $0.sign == .dayOff }?.text == """
                Days off lower the target and count as on site: vacation, sick days and \
                non-working holidays.
                """
        )
    }

    @Test
    func `each sign of the picture is explained once`() {
        #expect(lines.map(\.sign) == [.work, .onSite, .atHome, .dayOff, .today])
        #expect(Set(lines.map(\.text)).count == lines.count)
        #expect(Set(lines.map(\.id)).count == lines.count)
    }

    @Test
    mutating func `[SR-07caefd9bcf7/AK-fmvz] without a commute title no rule is about places`() {
        let used = lines
        scenario.select("Commute", in: .commute, isSelected: false)
        #expect(lines.map(\.sign) == [.work, .dayOff, .today])
        #expect([lines.first, lines.last] == [used.first, used.last])
        #expect(
            lines[1].text
                == "Days off lower the target: vacation, sick days and non-working holidays."
        )
    }
}
