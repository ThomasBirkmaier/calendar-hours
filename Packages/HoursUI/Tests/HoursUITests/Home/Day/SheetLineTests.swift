import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The room of a text on the sheet of a day")
struct SheetLineTests {
    private static let long = "Preparation of the quarterly review with everybody from four teams"

    @Test(arguments: [1, 1.235])
    func `a title goes on in the next line when it comes closer to the times than 14`(
        scale: Double
    ) {
        let widths = TextWidths()
        let size = 13 * scale
        let times = widths.width(of: "07:36 – 08:15", size: size, weight: .regular)
        let title = widths.width(of: "Workshop", size: size, weight: .medium)
        func line(_ width: Double) -> SheetLine {
            let text = SheetText(id: 0, title: "Workshop", kind: nil, times: "07:36 – 08:15")
            return SheetLine(text, in: width, scale: scale, widths)
        }
        let wide = line(title + 14 + times)
        #expect(wide.lines == 1 && abs(wide.title - title) < 0.001)
        #expect(line(title + 14 + times - 2).lines > 1)
        #expect(line(10).title == 0)
    }

    @Test
    func `words without times have the whole width`() {
        let words = SheetText(id: -1, title: Self.long, kind: nil, times: nil)
        let line = SheetLine(words, in: 300, scale: 1, TextWidths())
        #expect(line.title == 300 && line.lines == 2)
    }

    @Test(arguments: [100.0, 140, 180, 240, 300])
    func `a text is drawn in as many lines as it has room for`(width: Double) {
        let widths = TextWidths()
        for title in [Self.long, "Train", "Reisekostenabrechnungsbesprechung am Nachmittag"] {
            let text = SheetText(id: 0, title: title, kind: "Commute", times: nil)
            let line = SheetLine(text, in: width, scale: 1, widths)
            let written = line.runs.reduce(into: AttributedString()) { whole, run in
                var part = AttributedString(run.text)
                part.font = .system(size: 13, weight: Font.Weight(run.weight)).monospacedDigit()
                part.kern = run.kern
                whole += part
            }
            var height = 0.0
            let view = Text(written).modifier(LineHeight(size: 13, line: 16.0 / 13))
            ImageRenderer(content: view.frame(width: width))
                .render { size, _ in
                    height = size.height
                }
            #expect(abs(height - Double(line.lines) * 16) < 1, "\(title) in \(width)")
        }
    }
}
