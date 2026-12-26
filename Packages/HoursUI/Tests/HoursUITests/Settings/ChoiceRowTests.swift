import AppKit
import CoreGraphics
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The row of a choice")
struct ChoiceRowTests {
    private static let long = "Office of the regional planning commission and its guests"

    /// Returns a row without a dot in front of its name.
    private func row(
        _ name: String,
        mark: String? = nil,
        week: [Double] = [],
        width: Int = 362,
    ) -> some View {
        ChoiceRow(
            name: name,
            mark: mark,
            week: week,
            evidence: "41.6\u{202F}h",
            widest: "24 full days",
            state: .chosen,
        ) {
            // Nothing stands in front of the name.
            EmptyView()
        }
        .frame(width: Double(width))
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Draws such a row.
    private func drawing(
        _ name: String,
        mark: String? = nil,
        week: [Double] = [],
        width: Int = 362,
    ) -> Drawing {
        let row = row(name, mark: mark, week: week, width: width)
        return Drawing(of: row, on: .white, width: width, height: 200)
    }

    /// Returns how high such a row is.
    private func height(width: Int, mark: String? = nil) -> Double {
        NSHostingView(rootView: row("Train", mark: mark, width: width)).fittingSize.height
    }

    @Test
    func `a name stands on the middle of its row, and above a mark both fit into it`() {
        #expect(drawing("Train").feet(from: 0, to: 60) == [27])
        #expect(drawing("Train", mark: "iCloud").feet(from: 0, to: 60) == [20, 36])
        // What speaks for the choice stands on the line of a name without a mark, up to a pixel.
        let evidence = drawing("Train").feet(from: 260, to: 325)
        #expect(evidence == [27] || evidence == [28])
    }

    @Test(arguments: [nil, "iCloud"])
    func `a long name goes on in further lines and its foot stays`(mark: String?) {
        let name = "Hall in the old mill at the end of the field behind the farm of the miller"
        let feet = drawing(name, mark: mark).feet(from: 0, to: 60)
        let first = mark == nil ? 27 : 20
        #expect(feet.count > (mark == nil ? 1 : 2) && feet.first == first)
        let names = mark == nil ? feet : feet.dropLast()
        for (index, foot) in names.enumerated() { #expect(abs(foot - first - 20 * index) <= 1) }
        #expect(mark == nil || feet.last == (names.last ?? 0) + 16)
    }

    // Its letters are larger than those of a mark and clear of the ones that go below a line.
    @Test
    func `what speaks for a choice stands lower below a name than a mark`() {
        #expect(drawing("Train", width: 110).feet(from: 0, to: 60) == [20, 40])
        #expect(
            drawing("Train", mark: "iCloud", width: 110).feet(from: 0, to: 60) == [20, 36, 56]
        )
        // The row grows by all that does not fit into it.
        #expect(height(width: 110) == height(width: 362) + 4)
        #expect(height(width: 110, mark: "iCloud") == height(width: 362, mark: "iCloud") + 20)
    }

    // The largest text that a device shows, and the signs as large as they get beside it.
    @Test
    func `beside the largest text the bars leave the name its room`() {
        // Returns how high the row of a calendar with this name is.
        func height(_ name: String, week: [Double] = [1, 1, 1, 1, 1, 0, 0]) -> Double {
            let row = row(name, week: week, width: 336)
                .environment(\.textScale, 53.0 / 17)
                .environment(\.signScale, 1.6)
            return NSHostingView(rootView: row).fittingSize.height
        }
        // A word that is too long for its line would go on in the next one.
        #expect(height("Calendar") == height("Work") && height("Calendar") < height(Self.long))
        // The bars stand below it.
        #expect(height("Work") > height("Work", week: []) + 30)
    }

    @Test(arguments: [280, 362])
    func `a row keeps the shape of the week, whatever its name`(width: Int) {
        let drawing = drawing(Self.long, week: [1, 1, 1, 1, 1, 0, 0], width: width)
        // The strokes of the letters are thinner than the bars.
        let bars = (0..<width - 3)
            .filter { left in
                (0..<150)
                    .contains { top in
                        drawing.contents(of: CGRect(x: left, y: top, width: 3, height: 10))
                            .allSatisfy { $0 < 60 }
                    }
            }
        #expect(!bars.isEmpty)
        #expect(drawing.feet(from: 0, to: 60).count > 1)
    }
}
