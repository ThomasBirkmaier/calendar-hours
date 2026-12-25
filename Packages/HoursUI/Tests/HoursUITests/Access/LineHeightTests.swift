import CoreGraphics
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The height of the lines of a text")
struct LineHeightTests {
    /// Returns how high lines of a text are drawn, in points.
    private static func height(of lines: Int, size: Double, line: Double) -> Double {
        var height = 0.0
        let text = Array(repeating: "Match", count: lines).joined(separator: "\n")
        let view = Text(verbatim: text).font(.system(size: size))
            .modifier(LineHeight(size: size, line: line))
        ImageRenderer(content: view).render { drawn, _ in height = drawn.height }
        return height
    }

    @Test(arguments: [13, 15, 17, 18.525, 20.25], [1, 2, 8])
    func `every line is as high as it was asked for`(size: Double, lines: Int) {
        let height = Self.height(of: lines, size: size, line: 1.4)
        // The system rounds the height of the whole text up, but not that of each line.
        let more = height - Double(lines) * size * 1.4
        #expect(more > -0.01 && more < 1)
    }

    @Test
    func `a single line can be lower than the font has it`() {
        #expect(abs(Self.height(of: 1, size: 34, line: 1.15) - 39.1) < 0.01)
    }
}
