import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The rules on their panel")
struct RulesTextTests {
    @Test
    func `the longest rule goes on in a second line and keeps its row`() async throws {
        let test = try TestSession()
        await test.follow()
        test.finish(.rules)
        let rules = try #require(try test.figures().shownRules)
        let place = try #require(rules.lines.firstIndex { $0.sign == .dayOff })
        let drawing = Drawing(of: RulesText(page: rules), on: .white, width: 372, height: 240)
        let feet = drawing.feet(from: 60, to: 372)
        // All others have one line.
        #expect(feet.count == rules.lines.count + 1)
        let top = 9 + 40 * place
        #expect(feet.filter { top..<top + 40 ~= $0 }.count == 2)
    }
}
