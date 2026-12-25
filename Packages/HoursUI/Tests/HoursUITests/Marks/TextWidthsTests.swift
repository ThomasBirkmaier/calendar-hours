import CoreGraphics
import SwiftUI
import Testing

@testable import HoursScreen
@testable import HoursUI

@MainActor
@Suite("How wide a text is")
struct TextWidthsTests {
    private typealias Style = HoursScreen.TextStyle

    /// Returns the width that SwiftUI gives a text on one line.
    private static func drawnWidth(of text: String, _ style: Style) -> Double {
        let view = Text(verbatim: text).font(Font(style)).lineLimit(1).fixedSize()
        var width = 0.0
        ImageRenderer(content: view).render { size, _ in width = size.width }
        return width
    }

    @Test(
        arguments: ["Focus", "Whit Monday", "12:00", "No work, no commute", "–"],
        [HoursScreen.TextStyle.Weight.regular, .medium, .semibold, .bold],
    )
    func `a text is measured as wide as it is drawn`(
        text: String,
        weight: HoursScreen.TextStyle.Weight,
    ) {
        let style = Style(size: 13, weight: weight)
        let width = TextWidths().width(of: text, in: style)
        #expect(width > 5)
        // SwiftUI goes up to the next pixel.
        #expect(abs(Self.drawnWidth(of: text, style) - width) <= 1)
    }

    @Test
    func `a text in another size or weight has a width of its own`() {
        let widths = TextWidths()
        let small = widths.width(of: "Focus", in: Style(size: 13, weight: .regular))
        let large = widths.width(of: "Focus", in: Style(size: 26, weight: .regular))
        let bold = widths.width(of: "Focus", in: Style(size: 13, weight: .bold))
        #expect(large > small * 1.8 && bold > small)
        #expect(widths.width(of: "Focus", in: Style(size: 13, weight: .regular)) == small)
    }
}
