import CoreGraphics
import HoursCore
import HoursScreen
import SwiftUI
import Testing
import WidgetKit

@testable import HoursUI

@MainActor
@Suite("The days of a week in a widget")
struct WeekLineViewTests {
    private static let box = CGRect(x: 10, y: 10, width: 280, height: 20)
    private static let grid = PixelGrid(density: 1)

    private let line: WeekLine

    /// The week with days on site and at home in the invented calendars.
    init() async throws {
        let reader = try WidgetReader(on: Day(14, in: Month(10, of: 2_026)))
        let page = try #require(await reader.timeline(.small).entries.first).page
        line = try #require(page.rows.first?.week)
    }

    private func drawing(hasLetters: Bool, in box: CGRect = Self.box) -> Drawing {
        let view = WeekLineView(line: line, box: box, hasLetters: hasLetters, grid: Self.grid)
        return Drawing(
            of: view.environment(\.palette, TonePalette(.light, .standard)),
            on: .white,
            width: 300,
            height: 40,
        )
    }

    /// Returns the inner part of a day, without its outline.
    private func inside(_ block: WeekLine.Block) -> CGRect {
        block.box(on: Self.box, Self.grid).insetBy(dx: 3, dy: 3)
    }

    @Test
    func `the letter of a day on site is a hole in its block`() throws {
        let office = line.blocks.first(where: \.isFilled)
        let block = try #require(office)
        let filled = drawing(hasLetters: false).contents(of: inside(block))
        #expect(filled.allSatisfy { $0 < 100 })
        let cut = drawing(hasLetters: true).contents(of: inside(block))
        #expect(cut.contains { $0 > 200 } && cut.contains { $0 < 100 })
    }

    @Test
    func `a day at home is an outline around its letter`() throws {
        let block = try #require(line.blocks.first { !$0.isFilled })
        #expect(!drawing(hasLetters: false).isPainted(in: inside(block)))
        #expect(drawing(hasLetters: true).isPainted(in: inside(block)))
        let outline = block.box(on: Self.box, Self.grid).insetBy(dx: -1, dy: -1)
        #expect(drawing(hasLetters: false).isPainted(in: outline))
    }

    @Test
    func `a day that is too narrow for its letter has none`() {
        let narrow = CGRect(x: 10, y: 10, width: 30, height: 20)
        let area = CGRect(x: 0, y: 0, width: 300, height: 40)
        let drawings = [true, false].map { drawing(hasLetters: $0, in: narrow).contents(of: area) }
        #expect(drawings[0] == drawings[1])
    }
}
