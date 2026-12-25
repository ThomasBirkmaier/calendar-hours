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
        isOfMonth: Bool = false,
    ) async throws -> Drawing {
        let page = try #require(await reader.timeline(form).entries.first).page
        return Drawing(
            of: WidgetView(page: page, isOfMonth: isOfMonth, shape: shape),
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
        for isOfMonth in [false, true] {
            let form = isOfMonth ? WidgetPage.Form.medium : .small
            let drawing = try await drawing(reader, .small, form, size: size, isOfMonth: isOfMonth)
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
}
