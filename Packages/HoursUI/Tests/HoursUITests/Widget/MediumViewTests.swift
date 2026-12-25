import CoreGraphics
import HoursCore
import HoursScreen
import SwiftUI
import Testing
import WidgetKit

@testable import HoursUI

@MainActor
@Suite("The medium widget with and without days on site")
struct MediumViewTests {
    private static let today = Day(14, in: Month(10, of: 2_026))
    private static let size = CGSize(width: 364, height: 170)
    /// A part of the upright hairline between the first level one and the letters of the month.
    private static let upright = CGRect(x: 251, y: 72, width: 4, height: 7)

    /// Takes away the only title of the invented calendars that stands for a commute.
    private static func dropCommute(in settings: inout SettingsDocument) {
        let title = EventTitle("Office commute")
        settings.select(title, in: .commute, isSelected: false, at: .distantFuture)
    }

    /// Lets the calendar of vacation be missing.
    private static func dropVacation(in settings: inout SettingsDocument) {
        let gone = CalendarDescription(title: "Days off", account: "Cloud")
        settings.assign(.vacation, to: gone, at: .distantFuture)
    }

    /// Returns the first page and a drawing of it.
    private func widget(
        _ edit: @escaping (inout SettingsDocument) -> Void
    ) async throws -> (page: WidgetPage, drawing: Drawing) {
        let reader = try WidgetReader(on: Self.today, edit)
        let page = try #require(await reader.timeline(.medium).entries.first).page
        let view = WidgetView(page: page, shape: .medium)
        let (width, height) = (Int(Self.size.width), Int(Self.size.height))
        return (page, Drawing(of: view, on: .white, width: width, height: height))
    }

    @Test
    func `without days on site the hours and their lines have the whole width`() async throws {
        let (page, drawing) = try await widget(Self.dropCommute)
        #expect(MediumPlaces.of(page) == .alone)
        // The names stand on the feet of the page, and the figures end at the margin.
        #expect(drawing.feet(from: 16, to: 26).contains(30))
        for foot in [30, 91, 137] {
            let figure = CGRect(x: 340, y: foot - 11, width: 8, height: 11)
            #expect(drawing.isPainted(in: figure))
        }
        // The rail and the notches of a target end near 0.94 of the width.
        for line in [104, 150] {
            #expect(drawing.isPainted(in: CGRect(x: 326, y: line - 5, width: 4, height: 10)))
        }
        #expect(drawing.contents(of: Self.upright).allSatisfy { $0 > 250 })
    }

    @Test
    func `without days on site the days of the week have their letters`() async throws {
        let (page, drawing) = try await widget(Self.dropCommute)
        let monday = try #require(page.rows.first?.week?.blocks.first)
        let width = Self.size.width - 32
        let block = CGRect(x: 16, y: 41, width: width * monday.length, height: 18)
        let inside = drawing.contents(of: block.insetBy(dx: 4, dy: 3))
        // The letter is a hole in a filled block.
        #expect(inside.contains { $0 > 150 } && inside.count { $0 < 80 } > inside.count / 2)
    }

    @Test
    func `without days on site a cause has a line of its own at the foot`() async throws {
        let (page, drawing) = try await widget { settings in
            Self.dropCommute(in: &settings)
            Self.dropVacation(in: &settings)
        }
        #expect(MediumPlaces.of(page) == .aboveNote)
        let note = try #require(page.note)
        #expect(note.text != note.short)
        let words = Text(verbatim: note.text).lettering(WidgetDesign.Size.note, .regular)
        let end = 16 + Int(Drawing.width(of: words))
        let line = CGRect(x: 0, y: 144, width: 364, height: 13)
        let row = drawing.contents(of: line)
        let columns = (0..<364)
            .filter { left in
                (0..<13).contains { row[$0 * 364 + left] < 200 }
            }
        #expect(abs((columns.first ?? 0) - 16) <= 1 && abs((columns.last ?? 0) - end) <= 2)
        // Month and year have no line, but a hairline below each of them.
        for level in [70, 104, 138] {
            let hairline = drawing.contents(of: CGRect(x: 16, y: level - 1, width: 332, height: 2))
            #expect(hairline.count { $0 < 250 } >= 332)
        }
        #expect(drawing.isPainted(in: CGRect(x: 340, y: 114, width: 8, height: 11)))
    }

    @Test
    func `with days on site a cause stands beside the hours`() async throws {
        let (page, drawing) = try await widget(Self.dropVacation)
        #expect(MediumPlaces.of(page) == .besideRates)
        #expect(drawing.contents(of: Self.upright).count { $0 < 250 } >= 7)
        #expect(drawing.isPainted(in: CGRect(x: 268, y: 21, width: 80, height: 11)))
        #expect(!drawing.isPainted(in: CGRect(x: 16, y: 147, width: 80, height: 13)))
    }
}
