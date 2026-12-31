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

    /// The week with days on site and at home in the even calendars.
    init() async throws {
        let reader = try WidgetReader(on: Day(14, in: Month(10, of: 2_026)))
        let page = try #require(await reader.timeline(.small).entries.first).page
        line = try #require(page.rows.first?.week)
    }

    private func drawing(_ look: WeekLook, in box: CGRect = Self.box) -> Drawing {
        let view = WeekLineView(line: line, box: box, look: look, grid: Self.grid)
        return Drawing(
            of: view.environment(\.palette, TonePalette(.light, .standard)),
            on: .white,
            width: 300,
            height: 40,
        )
    }

    /// Returns the inner part of a day, without its outline.
    private func inside(_ block: WeekLine.Block) -> CGRect {
        block.box(on: Self.box, air: 1, Self.grid).insetBy(dx: 3, dy: 3)
    }

    @Test
    func `the letter of a day on site is light on its block`() throws {
        let office = line.blocks.first(where: \.isFilled)
        let block = try #require(office)
        let filled = drawing(.plain).contents(of: inside(block))
        #expect(filled.allSatisfy { $0 < 100 })
        let words = drawing(.letters).contents(of: inside(block))
        #expect(words.contains { $0 > 200 } && words.contains { $0 < 100 })
    }

    @Test
    func `on a wallpaper the letter of a day on site is a hole in its block`() throws {
        let office = line.blocks.first(where: \.isFilled)
        let block = try #require(office)
        let view = WeekLineView(line: line, box: Self.box, look: .letters, grid: Self.grid)
        let palette = TonePalette(.light, .standard).onWallpaper()
        let contents = Drawing(
            of: view.environment(\.palette, palette),
            on: .gray,
            width: 300,
            height: 40,
        )
        .contents(of: inside(block))
        let darkest = try #require(contents.min())
        let lightest = try #require(contents.max())
        // Nothing in the block is lighter than the wallpaper that shows through.
        let wallpaper = Int(Drawing(of: Color.clear, on: .gray).brightness(0, 0))
        #expect(darkest < 60 && Int(lightest) > 100 && Int(lightest) <= wallpaper + 2)
    }

    @Test
    func `a day at home is an outline around its letter`() throws {
        let block = try #require(line.blocks.first { !$0.isFilled })
        #expect(!drawing(.plain).isPainted(in: inside(block)))
        #expect(drawing(.letters).isPainted(in: inside(block)))
        let outline = block.box(on: Self.box, air: 1, Self.grid).insetBy(dx: -1, dy: -1)
        #expect(drawing(.plain).isPainted(in: outline))
    }

    @Test
    func `a day that is too narrow for its letter has none`() {
        let narrow = CGRect(x: 10, y: 10, width: 30, height: 20)
        let area = CGRect(x: 0, y: 0, width: 300, height: 40)
        let drawings = [WeekLook.letters, .plain]
            .map { drawing($0, in: narrow).contents(of: area) }
        #expect(drawings[0] == drawings[1])
    }

    @Test
    func `on the glass a day has its letter above its hours`() throws {
        let block = try #require(line.blocks.first { !$0.isFilled })
        let days = CGRect(x: 10, y: 2, width: 280, height: 36)
        let day = block.box(on: days, air: 1.5, Self.grid).insetBy(dx: 3, dy: 3)
        let halves = day.divided(atDistance: 16, from: .minYEdge)
        let glass = drawing(.glass, in: days)
        #expect(glass.isPainted(in: halves.slice) && glass.isPainted(in: halves.remainder))
        #expect(!drawing(.plain, in: days).isPainted(in: day))
    }

    @Test
    func `the days of the list are lighter than those on the glass`() throws {
        let filled = line.blocks.first(where: \.isFilled)
        let block = try #require(filled)
        let place = inside(block)
        let tones = [WeekLook.plain, .list].map { drawing($0).contents(of: place).max() ?? 255 }
        #expect(tones[0] < 60 && tones[1] > 100 && tones[1] < 180)
    }
}
