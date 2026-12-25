import CoreGraphics
import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The list of all other calendars")
struct OthersListTests {
    private let test: TestSession

    init() async throws {
        test = try TestSession()
        await test.follow()
    }

    /// Draws the other calendars as the home screen has them now.
    private func drawing() throws -> Drawing {
        let others = try #require(try test.figures().others)
        let view = OthersView(others: others, measures: test.measures) { step in
            Issue.record("Nobody has asked for \(step).")
        }
        return Drawing(of: Board { view }, on: .white, width: 440, height: 860)
    }

    /// Returns the places of the name and of the hours in a cell, 10 high on their foot.
    private func texts(in cell: CGRect) -> [CGRect] {
        let top = cell.midY - 5
        return [cell.minX, cell.maxX - 14].map { CGRect(x: $0, y: top, width: 14, height: 10) }
    }

    @Test
    func `all calendars stand in their places below the header`() throws {
        test.finish(.tap(.others(.week)))
        let drawing = try drawing()
        let cells = test.measures.cells.map { CGRect($0) }
        #expect(cells.count == 4)
        for cell in cells {
            #expect(texts(in: cell).allSatisfy(drawing.isPainted(in:)), "\(cell)")
        }
        let foot = test.measures.heights.calendars
        let left = test.measures.columns.left
        #expect(drawing.isPainted(in: CGRect(x: left, y: foot - 11, width: 60, height: 11)))
        // The sign behind the name closes the list.
        #expect(drawing.isPainted(in: CGRect(x: left + 74, y: foot - 9, width: 20, height: 8)))
    }

    @Test
    func `the line goes when the list opens, and is as before when it closes`() throws {
        let whole = CGRect(x: 0, y: 0, width: 440, height: 860)
        let line = try drawing()
        test.finish(.tap(.others(.week)))
        // Between the two columns of the list.
        let heights = test.measures.heights
        let gap = CGRect(
            x: 208,
            y: heights.others,
            width: 24,
            height: heights.strip - heights.others,
        )
        #expect(line.isPainted(in: gap))
        #expect(try !drawing().isPainted(in: gap))
        test.finish(.tap(.others(.week)))
        #expect(try drawing().contents(of: whole) == line.contents(of: whole))
    }

    @Test
    func `the days that a month still needs make room for the row below`() throws {
        let columns = test.measures.columns
        let place = { [test] in
            let foot = test.measures.heights.month + test.measures.heights.rowNote
            return CGRect(x: columns.right - 60, y: foot - 9, width: 60, height: 9)
        }
        let row = { [test] in
            let figures = try test.figures()
            return PeriodRowView(
                row: figures.month,
                onSite: figures.onSite(beside: figures.month),
                openRate: nil,
                top: test.measures.heights.month,
                measures: test.measures,
            )
        }
        let painted = {
            let view = try row()
            return Drawing(of: Board { view }, on: .white, width: 440, height: 860)
                .isPainted(in: place())
        }
        #expect(try painted())
        test.finish(.tap(.others(.week)))
        #expect(try !painted())
    }

    @Test
    func `calendars without a place are counted in the last one, which leads to them`() throws {
        let others = try #require(try test.figures().others)
        let names = others.all.map(\.name)
        let page = { first, places in
            CalendarCell.page(of: others, after: first, in: places)
                .map { cell in
                    switch cell.content {
                    case .calendar(let figure): figure.name
                    case .more(let count): count
                    }
                }
        }
        #expect(names.count == 4)
        #expect(page(0, 4) == names)
        #expect(page(0, 6) == names)
        #expect(page(0, 2) == [names[0], "+3"])
        #expect(page(1, 2) == [names[1], "+2"])
        #expect(page(2, 2) == Array(names.suffix(2)))
    }

    @Test
    func `the rows come one after another and go the same way back`() {
        let rows = (0..<7).map { ListTime.row($0) }
        for (row, next) in zip(rows, rows.dropFirst()) {
            #expect(row.wait(opens: true) < next.wait(opens: true))
            #expect(row.wait(opens: false) > next.wait(opens: false))
        }
        for opens in [true, false] {
            let ends = rows.map { $0.wait(opens: opens) + $0.seconds(opens: opens) }
            #expect(ends.allSatisfy { $0 < (opens ? 0.501 : 0.361) })
        }
        // The line has gone before the first row comes, and comes when all have gone.
        let (line, first) = (ListTime.line, rows[0])
        #expect(line.wait(opens: true) + line.seconds(opens: true) < first.wait(opens: true))
        #expect(
            line.wait(opens: false) >= first.wait(opens: false) + first.seconds(opens: false)
        )
    }

    @Test
    func `an exploring finger finds each calendar where it is seen`() throws {
        test.finish(.tap(.others(.week)))
        let others = try #require(try test.figures().others)
        let stops = test.stops()
        for (index, figure) in others.all.enumerated() {
            let stop = stops.first { $0.element.tap == .step(figure.step) }
            #expect(stop?.box == test.measures.boxOfCell(index), "\(figure.name)")
        }
    }

    @Test(arguments: [3, 4, 5, 9])
    func `every calendar is found by VoiceOver at a place of its own`(count: Int) {
        test.finish(.tap(.others(.week)))
        let boxes = test.measures.boxesOfList(for: count)
        #expect(boxes.count == count)
        #expect(boxes.allSatisfy { $0.width >= 24 && $0.height >= 24 })
        for (index, box) in boxes.enumerated() {
            for other in boxes.dropFirst(index + 1) {
                #expect(box.insetBy(dx: 0.01, dy: 0.01).intersects(other) == false)
            }
        }
    }
}
