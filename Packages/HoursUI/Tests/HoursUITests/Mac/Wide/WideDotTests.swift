import CoreGraphics
import HoursDevice
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The dots of the other calendars in a page and in a sheet")
struct WideDotTests {
    private let test: TestSession

    init() async throws {
        test = try TestSession()
        await test.follow()
    }

    /// Returns the points that the colours of the calendars paint in a window.
    private func dots(in window: WideWindow) throws -> [CGPoint] {
        let view = try test.homeView()
        let drawings = [[:], test.session.model.colors]
            .map { colors in
                Drawing(
                    of: view.environment(\.calendarColors, colors),
                    on: .white,
                    width: Int(window.box.width),
                    height: Int(window.box.height),
                )
            }
        return (0..<drawings[0].height)
            .flatMap { top in
                (0..<drawings[0].width)
                    .filter { drawings[0].brightness($0, top) != drawings[1].brightness($0, top) }
                    .map { CGPoint(x: $0, y: top) }
            }
    }

    @Test
    func `on a sheet they begin with the places of their calendars`() throws {
        WideWindow.sheet.open(test)
        let count = try #require(test.lineup(of: try test.figures())).figures.count
        let boxes = test.measures.places.dropFirst()
            .prefix(count)
            .map { place in
                CGRect(x: place.left, y: (place.top + place.bottom) / 2 - 4, width: 8, height: 8)
                    .integral
            }
        let dots = try dots(in: .sheet)
        #expect(count > 1 && boxes.count == count)
        #expect(dots.allSatisfy { dot in boxes.contains { $0.contains(dot) } })
        #expect(boxes.allSatisfy { box in dots.count { box.contains($0) } > 40 })
    }

    @Test
    func `in the line of a page each calendar has one, with 8 behind it`() throws {
        WideWindow.page.open(test)
        let figures = try #require(test.lineup(of: try test.figures())).figures
        let columns = Set(try dots(in: .page).map(\.x)).sorted()
        let starts = columns.filter { !columns.contains($0 - 1) }
        #expect(!figures.isEmpty && starts.count == figures.count)
        #expect(8 * starts.count...9 * starts.count ~= columns.count)
        let place = CGRect(test.measures.others)
        #expect(columns.allSatisfy { place.minX + 40..<place.maxX ~= $0 })
        let drawing = Drawing(of: try test.homeView(), on: .white, width: 860, height: 600)
        for start in starts {
            let row = CGRect(x: start, y: place.minY + 2, width: 15, height: place.height - 4)
            #expect(!drawing.isPainted(in: row))
            #expect(drawing.isPainted(in: row.offsetBy(dx: 15, dy: 0)))
        }
    }

    @Test
    func `they take their room from the calendars that a line has`() throws {
        WideWindow.page.open(test)
        let others = try #require(try test.figures().others)
        let (dots, widths) = (test.measures.calendarDots, TextWidths())
        func count(in space: Double) -> Int? {
            OthersLineup(pageOf: others, with: dots, on: [], in: space, widths)?.figures.count
        }
        let line = try #require(others.lines.first { $0.figures.count == 2 })
        let texts = OthersRow.width(of: line, among: others, text: 1, widths)
        #expect(dots.dot == 8 && abs(dots.name - 16) < 1e-6)
        #expect(count(in: texts + 32.01) == 2)
        #expect(count(in: texts + 31.99) == 1)
    }
}
