import CoreGraphics
import HoursCore
import HoursDevice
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
        let view = OthersView(
            name: others.name.title,
            others: others,
            lineup: test.measures.lineup(of: others, test.session.widths),
            stage: others.isListed ? .list : .line,
            measures: test.measures,
            turn: { Issue.record("Nobody has turned a page.") },
            take: { Issue.record("Nobody has asked for \($0).") },
        )
        return Drawing(
            of: Board { view }.environment(\.calendarColors, test.session.model.colors),
            on: .white,
            width: 440,
            height: 860,
        )
    }

    /// Returns the places of the name and of the hours in a cell, 10 high on their foot.
    private func texts(in cell: CGRect) -> [CGRect] {
        let top = cell.midY - 5
        return [cell.minX + 16, cell.maxX - 14]
            .map { CGRect(x: $0, y: top, width: 14, height: 10) }
    }

    @Test
    func `all calendars stand in their places below the header`() throws {
        test.finish(.tap(.others(.week)))
        let drawing = try drawing()
        let cells = test.measures.cells.map { CGRect($0) }
        // The work stands in front of the four calendars.
        #expect(cells.count == 6)
        for cell in cells.prefix(5) {
            #expect(texts(in: cell).allSatisfy(drawing.isPainted(in:)), "\(cell)")
        }
        let foot = test.measures.heights.calendars
        let left = test.measures.columns.left
        #expect(drawing.isPainted(in: CGRect(x: left, y: foot - 11, width: 60, height: 11)))
        // Nothing stands behind the name up to the cross at the end.
        let right = test.measures.columns.right
        let gap = CGRect(x: left + 80, y: foot - 11, width: right - left - 95, height: 11)
        #expect(!drawing.isPainted(in: gap))
        #expect(drawing.isPainted(in: CGRect(x: right - 11, y: foot - 11, width: 12, height: 12)))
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
        test.finish(.close)
        #expect(try drawing().contents(of: whole) == line.contents(of: whole))
    }

    @Test
    func `the events of one of its calendars take its place, and the way back leads to it`() throws
    {
        let whole = CGRect(x: 0, y: 0, width: 440, height: 860)
        test.finish(.tap(.others(.week)))
        let list = try drawing()
        test.finish(try #require(try test.figures().others).all[1].step)
        #expect(try test.figures().others?.isListed == false)
        test.finish(.back)
        #expect(try drawing().contents(of: whole) == list.contents(of: whole))
        #expect(try test.figures().others?.isListed == true)
    }

    @Test
    func `the list has a line below the calendar from which it has been opened`() throws {
        test.finish(.tap(.others(.week)))
        let study = try #require(try test.figures().others).all[1]
        let cell = CGRect(test.measures.cells[2])
        // Below the feet of the letters, where only a name with a long letter reaches as well.
        let line = CGRect(x: cell.minX + 16, y: cell.midY + 5 + 4, width: 24, height: 2)
        let dark = { [self] in
            try drawing().contents(of: line).count { $0 < 128 }
        }
        #expect(try dark() < 24)
        test.finish(study.step)
        test.finish(.tap(.others(.week)))
        #expect(try dark() >= 24)
    }

    @Test
    func `the days that a month still needs make room for the row below`() throws {
        let columns = test.measures.columns
        let place = { [test] in
            let foot = test.measures.heights.month.top + test.measures.heights.month.note
            return CGRect(x: columns.right - 60, y: foot - 9, width: 60, height: 9)
        }
        let row = { [test] in
            let figures = try test.figures()
            return PeriodRowView(
                row: figures.month,
                onSite: figures.onSite(beside: figures.month),
                hasSign: false,
                place: test.measures.month,
                measures: test.measures,
                widths: TextWidths(),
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
    func `for the titles of a calendar all of the list goes at once`() {
        let quickly = ListTime.line.animation(opens: true)
        for time in [ListTime.row(0), .row(3)] {
            #expect(time.animation(to: .eventsAfterList, belongsToList: true) == quickly)
            #expect(time.animation(to: .list, belongsToList: true) == time.animation(opens: true))
            #expect(time.animation(to: .line, belongsToList: true) == time.animation(opens: false))
        }
        // The calendars of the line come with the events, which lead them.
        #expect(ListTime.line.animation(to: .eventsAfterList, belongsToList: false) == nil)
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
        for (index, figure) in others.listed.enumerated() {
            let stop = stops.first { $0.element.tap == .step(figure.step) }
            #expect(stop?.box == test.measures.boxOfCell(index), "\(figure.name)")
        }
    }

    @Test(arguments: [0.85, 1, 1.3])
    func `the header can be tapped down to the first row`(text: Double) {
        let room = Room(size: Size(width: 440, height: 860), text: text, density: 2)
        test.session.adapt(to: room, reducesMotion: false)
        test.finish(.tap(.others(.week)))
        let measures = test.session.measures(at: test.clock.now, density: 2)
        let head = measures.headOfList
        #expect(head.maxY == measures.boxOfCell(0).minY)
        #expect(head.minY < measures.heights.calendars - 15 * text)
        #expect(abs(head.height - 43 * text) < 0.01)
    }

    @Test
    func `the line stands on the foot of its name in every frame`() {
        test.finish(.tap(.others(.week)))
        test.session.take(.tap(.others(.week)))
        for _ in 0..<12 {
            let measures = test.measures
            #expect(abs(measures.boxOfLine.midY + 5 - measures.heights.calendars) < 0.001)
            #expect(measures.boxOfLine.minY >= measures.heights.others)
            test.clock.go(on: 0.05)
        }
        test.rest()
        #expect(abs(test.measures.boxOfLine.maxY - test.measures.heights.strip) < 0.001)
    }

    @Test
    func `the last row fades while the strip rises over it`() {
        test.finish(.tap(.others(.week)))
        #expect((0..<6).map(test.measures.strengthOfCell).allSatisfy { $0 == 1 })
        // In the next year no calendar has an event yet, so only the row of the work is left.
        test.session.take(.move(52))
        test.clock.go(on: 0.6)
        let strengths = (0..<6).map(test.measures.strengthOfCell)
        #expect(strengths[..<2] == [1, 1] && strengths[2...].allSatisfy { $0 < 0.1 })
    }

    @Test
    func `a row falls into its place`() {
        let row = CGRect(x: 0, y: 0, width: 20, height: 10)
        let drawing = { phase in
            let bar = Color.black.frame(width: 20, height: 10)
            return Drawing(
                of: Falling(depth: Falling.way).apply(content: bar, phase: phase),
                on: .white,
                width: 20,
                height: 10,
            )
        }
        #expect(drawing(.identity).isPainted(in: row))
        #expect(!drawing(.willAppear).isPainted(in: row))
    }
}
