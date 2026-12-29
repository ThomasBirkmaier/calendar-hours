import CoreGraphics
import HoursCore
import HoursScreen
import SwiftUI
import Testing
import WidgetKit

@testable import HoursUI

@MainActor
@Suite("A widget as a whole")
struct WidgetViewTests {
    private static let today = Day(14, in: Month(10, of: 2_026))

    /// Draws the first page of a widget.
    private func drawing(
        _ reader: WidgetReader,
        _ shape: WidgetShape,
        _ form: WidgetPage.Form,
        size: CGSize,
    ) async throws -> Drawing {
        let page = try #require(await reader.timeline(form).entries.first).page
        return Drawing(
            of: WidgetView(page: page, shape: shape),
            on: .white,
            width: Int(size.width),
            height: Int(size.height),
        )
    }

    /// Returns whether something is painted closer to an edge than some points.
    private func touchesEdge(_ drawing: Drawing, _ air: Int) -> Bool {
        let (width, height) = (drawing.width, drawing.height)
        let sides = [
            CGRect(x: 0, y: 0, width: air, height: height),
            CGRect(x: width - air, y: 0, width: air, height: height),
            CGRect(x: 0, y: 0, width: width, height: air),
            CGRect(x: 0, y: height - air, width: width, height: air),
        ]
        return sides.contains { drawing.isPainted(in: $0) }
    }

    @Test(arguments: [CalendarAccess.granted, .denied], [141, 155, 170, 182])
    func `a small widget keeps its margins in every size`(
        access: CalendarAccess,
        side: Int,
    ) async throws {
        let reader = try WidgetReader(on: Self.today, access: access)
        let size = CGSize(width: side, height: side)
        for form in [WidgetPage.Form.small, .month] {
            let drawing = try await drawing(reader, .small, form, size: size)
            #expect(drawing.foot > 0 && !touchesEdge(drawing, 10))
        }
    }

    @Test(arguments: [CalendarAccess.granted, .denied], [292, 329, 364, 382])
    func `a medium widget keeps its margins in every size`(
        access: CalendarAccess,
        width: Int,
    ) async throws {
        let reader = try WidgetReader(on: Self.today, access: access)
        let height = [292: 141, 329: 155, 364: 170, 382: 182][width] ?? 0
        let size = CGSize(width: width, height: height)
        let drawing = try await drawing(reader, .medium, .medium, size: size)
        #expect(drawing.foot > 0 && !touchesEdge(drawing, 10))
    }

    @Test(arguments: [
        (WidgetShape.small, WidgetPage.Form.small, 170, 31, 133), (.small, .month, 170, 31, 133),
        (.medium, .medium, 364, 32, 146),
    ])
    func `a cause alone stands in the place of the name above an empty rail`(
        shape: WidgetShape,
        form: WidgetPage.Form,
        width: Int,
        foot: Int,
        rail: Int,
    ) async throws {
        let reader = try WidgetReader(on: Self.today, access: .denied)
        let size = CGSize(width: width, height: 170)
        let drawing = try await drawing(reader, shape, form, size: size)
        // The rail is light, so everything that is not white counts.
        let middle = CGRect(x: 0, y: rail, width: width, height: 1)
        let row = drawing.contents(of: middle)
        #expect(row.firstIndex { $0 < 250 } == 16 && row.lastIndex { $0 < 250 } == width - 17)
        #expect(drawing.feet(from: 16, to: width - 16).first.map { abs($0 - foot) <= 1 } == true)
        #expect(!drawing.isPainted(in: CGRect(x: 0, y: 80, width: width, height: 40)))
    }

    @Test(arguments: [ColorScheme.light, .dark])
    func `without hues the hours are the brightest and a rail is not`(
        scheme: ColorScheme
    ) async throws {
        let reader = try WidgetReader(on: Self.today, access: .denied)
        let empty = try #require(await reader.timeline(.small).entries.first).page
        let full = try WidgetReader(on: Self.today)
        let page = try #require(await full.timeline(.small).entries.first).page
        let drawings = [empty, page]
            .map { page in
                let view = WidgetView(page: page, shape: .small)
                    .environment(\.widgetRenderingMode, .vibrant)
                    .environment(\.colorScheme, scheme)
                return Drawing(of: view, on: .black, width: 170, height: 170)
            }
        let rail = drawings[0].contents(of: CGRect(x: 0, y: 133, width: 170, height: 1)).max()
        let hours = drawings[1].contents(of: CGRect(x: 14, y: 40, width: 80, height: 50)).max()
        #expect(rail.map { (0x90...0xA2).contains($0) } == true)
        #expect(hours == 0xFF)
    }

    @Test
    func `a cause goes on below in the small widget, one line further down`() async throws {
        let reader = try WidgetReader(on: Self.today) { settings in
            let gone = CalendarDescription(title: "Office", account: "Cloud")
            settings.assign(.work, to: gone, at: .distantFuture)
        }
        let size = CGSize(width: 170, height: 170)
        let drawing = try await drawing(reader, .small, .small, size: size)
        // The "W" of the first line and the "m" of the second one, whose feet are 19 apart.
        #expect(drawing.feet(from: 16, to: 27).prefix(2) == [31, 50])
    }

    @Test
    func `without a vacation calendar the month has its hours above the cause`() async throws {
        let reader = try WidgetReader(on: Self.today) { settings in
            let gone = CalendarDescription(title: "Days off", account: "Cloud")
            settings.assign(.vacation, to: gone, at: .distantFuture)
        }
        let size = CGSize(width: 170, height: 170)
        let drawing = try await drawing(reader, .small, .month, size: size)
        #expect(drawing.isPainted(in: CGRect(x: 14, y: 62, width: 60, height: 30)))
        #expect(drawing.isPainted(in: CGRect(x: 16, y: 148, width: 60, height: 10)))
        // Neither a bar nor a rail.
        let bar = drawing.contents(of: CGRect(x: 0, y: 115, width: 170, height: 25))
        #expect(bar.allSatisfy { $0 > 250 })
    }
}
