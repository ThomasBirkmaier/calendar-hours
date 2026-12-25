import CoreGraphics
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The other calendars side by side")
struct OthersLineTests {
    /// Draws the line of the other calendars in a window of a width.
    private static func drawing(_ test: TestSession, width: Int) throws -> Drawing {
        let line = OthersLine(
            others: try #require(try test.figures().others),
            measures: test.measures,
        ) { step in
            Issue.record("Nobody has asked for \(step).")
        }
        return Drawing(of: Board { line }, on: .white, width: width, height: 860)
    }

    @Test
    func `the width is that of the first view, and only the second one is seen`() {
        let views = WidestLayout {
            Color.black.frame(width: 60, height: 10).hidden()
            Color.black.frame(maxWidth: .infinity, maxHeight: 10)
        }
        let drawing = Drawing(of: views.fixedSize(), on: .white)
        #expect(drawing.isPainted(59, 5) && !drawing.isPainted(61, 5))
    }

    @Test(arguments: [(30.0, 30), (90, 50)])
    func `a view takes no more than its limit and no more than it needs`(ideal: Double, end: Int) {
        let view = AtMostLayout(width: 50) {
            Color.black.frame(maxWidth: ideal, maxHeight: 10)
        }
        let drawing = Drawing(of: view, on: .white)
        #expect(drawing.isPainted(end - 1, 5) && !drawing.isPainted(end + 1, 5))
    }

    @Test
    func `the calendars that do not fit are counted at the right edge`() async throws {
        let test = try TestSession()
        await test.follow()
        let others = try #require(try test.figures().others)
        #expect(others.all.count == 4)
        let drawing = try Self.drawing(test, width: 440)
        let heights = test.measures.heights
        let count = CGRect(
            x: 440 - 44,
            y: heights.others,
            width: 36,
            height: heights.strip - heights.others,
        )
        #expect(drawing.isPainted(in: count))
        // The digits keep free the room for the widest hours, so they never touch the count.
        let gap = CGRect(x: 440 - 60, y: heights.others + 1, width: 12, height: count.height - 1)
        #expect(!drawing.isPainted(in: gap))
    }
}
