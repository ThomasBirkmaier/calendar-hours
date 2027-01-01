import SwiftUI
import Testing

@testable import HoursUI

@Suite("The line of the target behind the columns")
struct TargetLineTests {
    private static let measures = WidgetMeasures(
        size: CGSize(width: 378, height: 394),
        grid: PixelGrid(density: 3),
        drawn: .large,
    )

    private func line(_ targets: [Double?]) -> TargetLine {
        TargetLine(targets: targets, measures: Self.measures)
    }

    @Test
    func `the same target in all weeks is one level line between the margins`() {
        let line = line(Array(repeating: 0.8, count: 7))
        let pieces = line.pieces
        #expect(pieces.count == 7 && Set(pieces.map(\.level)).count == 1)
        #expect(pieces.first?.left == 20 && pieces.last?.right == 358)
        let box = line.path(in: .zero).boundingRect
        #expect(box.height < 0.001 && abs(box.width - 338) < 0.001)
        #expect(abs(box.minY - WeeksDesign.top(of: 0.8)) < 0.34)
    }

    @Test
    func `a lower target lies lower between two curves`() {
        let line = line([0.8, 0.8, 0.8, 0.6, 0.8, 0.8, 0.8])
        let levels = line.pieces.map(\.level)
        #expect(levels[3] > levels[2] + 20 && levels[2] == levels[4])
        let box = line.path(in: .zero).boundingRect
        // The curves stay between both heights.
        #expect(abs(box.minY - levels[2]) < 0.001 && abs(box.maxY - levels[3]) < 0.001)
    }

    @Test
    func `the line goes on over a week without a target and is empty without any`() {
        let line = line([0.8, nil, 0.8, nil, nil, nil, nil])
        #expect(line.pieces.count == 2)
        #expect(line.path(in: .zero).boundingRect.minX == 20)
        #expect(self.line(Array(repeating: nil, count: 7)).path(in: .zero).isEmpty)
    }
}
