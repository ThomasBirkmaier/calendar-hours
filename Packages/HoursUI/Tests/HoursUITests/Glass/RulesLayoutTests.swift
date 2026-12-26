import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("Rules one below the other")
struct RulesLayoutTests {
    /// Returns where blocks of some heights stand in rows of 40 with a gap of 12 between them, and
    /// after them a block of 5 below all rows.
    private static func blocks(_ heights: [Double]) -> [ClosedRange<Int>] {
        let content = VStack(alignment: .leading, spacing: 0) {
            RulesLayout(row: 40, gap: 12) {
                ForEach(heights.indices, id: \.self) { index in
                    Color.black.frame(width: 20, height: heights[index])
                }
            }
            Color.black.frame(width: 20, height: 5)
        }
        let drawing = Drawing(of: content, on: .white, width: 60, height: 260)
        let feet = drawing.feet(from: 0, to: 60)
        return feet.map { foot in
            let head = (0..<foot).last { !drawing.isPainted(5, $0) } ?? -1
            return head + 1...foot - 1
        }
    }

    @Test
    func `rules that fit into their rows stand on the middle of them`() {
        #expect(Self.blocks([20, 36, 20]) == [10...29, 42...77, 90...109, 120...124])
    }

    @Test
    func `a gap stays free between rules that are higher than their rows`() {
        let blocks = Self.blocks([50, 50, 20, 20])
        #expect(blocks == [0...49, 62...111, 124...143, 164...183, 194...198])
    }
}
