import HoursCore
import Testing

@testable import HoursScreen

struct RulesPageTests {
    private var scenario = Scenario()

    private var lines: [RuleLine] { RulesPage(scenario.facts).lines }

    @Test
    func `[SR-f106c3554061/AK-b97n] days off count as on site`() {
        #expect(
            lines.first { $0.sign == .dayOff }?.text
                == "Vacation, sick days and holidays off: less target, count as on site."
        )
    }

    @Test
    func `[SR-f106c3554061/AK-wjc4] each sign of the picture is explained once`() {
        #expect(lines.map(\.sign) == [.work, .onSite, .atHome, .dayOff, .target, .today])
        #expect(Set(lines.map(\.text)).count == lines.count)
        #expect(Set(lines.map(\.id)).count == lines.count)
    }

    @Test
    func `the line of a week that falls short is explained by its sign and a few words`() {
        let rule = lines.first { $0.sign == .target }
        #expect(rule?.text == "A line above a week: below target.")
    }

    @Test
    mutating func `[SR-07caefd9bcf7/AK-fmvz] without a commute calendar no rule is about places`() {
        let used = lines
        scenario.assign(nil, to: Scenario.commute)
        #expect(lines.map(\.sign) == [.work, .dayOff, .target, .today])
        #expect([lines.first, lines.last] == [used.first, used.last])
        #expect(lines[1].text == "Vacation, sick days and holidays off: less target.")
    }
}
