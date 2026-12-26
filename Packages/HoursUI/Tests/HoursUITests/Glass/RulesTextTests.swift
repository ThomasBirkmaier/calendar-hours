import CoreGraphics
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
        let drawing = Drawing(of: RulesText(page: rules), on: .white, width: 372, height: 280)
        let feet = drawing.feet(from: 60, to: 372)
        // All others have one line.
        #expect(feet.count == rules.lines.count + 1)
        let top = 9 + 40 * place
        #expect(feet.filter { top..<top + 40 ~= $0 }.count == 2)
        // It needs no more room than the others, so the panel is as high as their rows.
        let size = Drawing.size(of: RulesText(page: rules).frame(width: 372))
        #expect(abs(size.height - Double(2 * 9 + 40 * rules.lines.count)) < 0.01)
    }

    @Test
    func `large text leaves a gap also between two rules with several lines`() async throws {
        let test = try TestSession()
        await test.follow()
        test.finish(.rules)
        let rules = try #require(try test.figures().shownRules)
        let text = RulesText(page: rules).environment(\.textScale, 1.35)
        let drawing = Drawing(of: text, on: .white, width: 372, height: 420)
        let feet = drawing.feet(from: 60, to: 372)
        // What is free between the letters of one line and those of the next one.
        let free = feet.dropLast()
            .map { foot in
                (foot..<420)
                    .prefix { !drawing.isPainted(in: CGRect(x: 60, y: $0, width: 312, height: 1)) }
                    .count
            }
        #expect(feet.count > rules.lines.count + 1)
        #expect(free.filter { $0 > 15 }.count == rules.lines.count - 1)
        #expect(free.filter { $0 < 13 }.count == feet.count - rules.lines.count)
    }
}
