import CoreGraphics
import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("What is seen above the strip")
struct HomePictureTests {
    private let test: TestSession

    init() throws {
        test = try TestSession()
    }

    /// Draws everything above the strip.
    private func drawing() throws -> Drawing {
        let figures = try test.figures()
        let picture = HomePicture(
            figures: figures,
            week: try test.drawing(),
            frames: test.session.frames(at: test.clock.now),
            isAtRest: test.session.screen.place.open == nil,
            onSite: test.session.onSite(of: figures, at: test.clock.now),
            daysOnSite: test.session.screen.place.open?.unitOnSite,
            measures: test.measures,
            widths: test.session.widths,
            meter: nil,
        )
        return Drawing(of: picture, on: .white, width: 440, height: 860)
    }

    /// Returns the places of the text at the left and at the right end of a line.
    private func ends(above foot: Double) -> [CGRect] {
        let columns = test.measures.columns
        return [columns.left, columns.right - 40]
            .map { CGRect(x: $0, y: foot - 14, width: 40, height: 14) }
    }

    @Test(arguments: [nil, Step.tap(.hours(.month)), .tap(.attendance(.month))])
    func `every name and every figure stands on its line`(step: Step?) async throws {
        await test.follow()
        if let step { test.finish(step) }
        let drawing = try drawing()
        let heights = test.measures.heights
        let feet = [
            heights.headline, heights.figure, heights.month.top + heights.month.figure,
            heights.year.top + heights.year.figure,
        ]
        for foot in feet {
            #expect(ends(above: foot).allSatisfy(drawing.isPainted(in:)), "at \(foot)")
        }
        // Nothing reaches into the line of the other calendars, which has a view of its own.
        let others = CGRect(
            x: 0,
            y: heights.others + 1,
            width: 440,
            height: heights.strip - heights.others - 1,
        )
        #expect(!drawing.isPainted(in: others))
    }

    @Test
    func `another week has another name and leaves the year as it is`() async throws {
        await test.follow()
        let first = try drawing()
        test.finish(.move(1))
        let second = try drawing()
        let measures = test.measures
        let name = CGRect(x: 0, y: 0, width: 300, height: measures.heights.headline + 6)
        #expect(first.contents(of: name) != second.contents(of: name))
        let top = measures.heights.year.top
        let year = CGRect(x: 0, y: top + 1, width: 100, height: measures.heights.month.figure)
        #expect(first.isPainted(in: year))
        #expect(first.contents(of: year) == second.contents(of: year))
    }
}
