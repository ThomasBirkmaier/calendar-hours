import CoreGraphics
import HoursCore
import HoursDevice
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The dots in the list of all other calendars")
struct ListDotTests {
    private let test: TestSession

    init() async throws {
        test = try TestSession()
        await test.follow()
    }

    /// Opens the list on a screen and draws it.
    private func drawing(height: Int, text: Double = 1) throws -> Drawing {
        let room = Room(size: Size(width: 440, height: Double(height)), text: text)
        test.session.adapt(to: room, reducesMotion: false)
        test.finish(.tap(.others(.week)))
        let others = try #require(try test.figures().others)
        let list = OthersList(others: others, isShown: true, stage: .list, measures: test.measures)
        {
            Issue.record("Nobody has turned a page.")
        } take: { step in
            Issue.record("Nobody has asked for \(step).")
        }
        return Drawing(
            of: Board { list }.environment(\.calendarColors, test.session.model.colors),
            on: .white,
            width: 440,
            height: height,
        )
    }

    /// Returns the box of all that is seen in front of the place of the name, or nil for nothing.
    private func dot(in cell: CGRect, of drawing: Drawing) -> CGRect? {
        let points = (Int(cell.minY) + 2..<Int(cell.maxY) - 2)
            .flatMap { top in
                (Int(cell.minX) - 8..<Int(cell.minX) + 16).map { (left: $0, top: top) }
            }
            .filter { drawing.isPainted($0.left, $0.top) }
        let (lefts, tops) = (points.map(\.left), points.map(\.top))
        guard let left = lefts.min(), let right = lefts.max(), let top = tops.min(),
            let foot = tops.max()
        else { return nil }
        return CGRect(x: left, y: top, width: right + 1 - left, height: foot + 1 - top)
    }

    @Test(arguments: [1, 1.235])
    func `each name has one of 8 below the beginning of its hairline`(text: Double) throws {
        let drawing = try drawing(height: 956, text: text)
        let cells = test.measures.cells.map { CGRect($0) }
        // The work stands in front of the four calendars.
        #expect(cells.count == 6)
        for cell in cells.prefix(5) {
            let dot = try #require(dot(in: cell, of: drawing))
            #expect(dot.minX == cell.minX && dot.width == 8 && 8...9 ~= dot.height, "\(dot)")
            #expect(abs(dot.midY - cell.midY) <= 1, "\(dot) in \(cell)")
        }
    }

    @Test
    func `the place that counts the other calendars has none`() throws {
        // On this screen the list has a single row.
        let drawing = try drawing(height: 560)
        let dots = test.measures.cells.map { dot(in: CGRect($0), of: drawing) }
        #expect(dots.count == 2 && dots[0] != nil && dots[1] == nil)
    }
}
