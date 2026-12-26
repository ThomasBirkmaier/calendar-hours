import CoreGraphics
import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("What is drawn above the strip in a page and in a sheet")
struct WideViewTests {
    private let test: TestSession

    init() async throws {
        test = try TestSession()
        await test.follow()
    }

    /// Draws everything above the strip.
    private func drawing(in window: WideWindow) throws -> Drawing {
        Drawing(
            of: try test.homeView(),
            on: .white,
            width: Int(window.box.width),
            height: Int(window.box.height),
        )
    }

    /// Returns how many words stand on the line of the hours of the week, where some free columns
    /// part two of them.
    private func words(in window: WideWindow) throws -> Int {
        let (drawing, measures) = (try drawing(in: window), test.measures)
        let isDark = (Int(measures.columns.left)..<Int(measures.columns.line))
            .map { column in
                let foot = measures.heights.figure
                return drawing.isPainted(
                    in: CGRect(x: Double(column), y: foot - 12, width: 1, height: 12)
                )
            }
        return isDark.indices
            .count { isDark[$0] && !isDark[$0...].prefix(7).dropFirst().contains(true) }
    }

    @Test(arguments: WideWindow.allCases)
    func `the difference stands behind the target, also with nothing open`(
        window: WideWindow
    ) throws {
        window.open(test)
        let view = try test.homeView()
        #expect(view.figures.week.difference.content != nil && view.measures.behindTarget == 1)
        #expect(try words(in: window) > 2)
        let week = view.figures.week
        #expect(Drawing.width(of: WeekRemark(week: week, strength: 1)) > 10)
        #expect(Drawing.width(of: WeekRemark(week: week, strength: 0)) == 0)
    }

    @Test
    func `on a sheet each calendar has its name and its hours in its place`() throws {
        WideWindow.sheet.open(test)
        let (drawing, places) = (try drawing(in: .sheet), test.measures.places.map(CGRect.init))
        let calendars = try #require(test.lineup(of: try test.figures())).figures
        #expect(!calendars.isEmpty && places.count == 6)
        for (index, place) in places.dropFirst().enumerated() {
            let (names, hours) = place.insetBy(dx: 0, dy: 2)
                .divided(atDistance: 40, from: .minXEdge)
            let isTaken = calendars.indices.contains(index)
            #expect(drawing.isPainted(in: names) == isTaken)
            let end = hours.divided(atDistance: 40, from: .maxXEdge).slice
            #expect(drawing.isPainted(in: end) == isTaken)
        }
    }

    @Test(arguments: WideWindow.allCases)
    func `the signs of the days take the place of the calendars`(window: WideWindow) throws {
        window.open(test)
        let measures = test.measures
        // The name of the period stays in front of both.
        let place = CGRect(measures.others).divided(atDistance: 90, from: .minXEdge).remainder
        let calendars = try drawing(in: window).contents(of: place)
        test.finish(.tap(.attendance(.month)))
        let key = try #require(try test.figures().dayKey)
        let signs = try drawing(in: window)
        #expect(!key.entries.isEmpty && signs.isPainted(in: place))
        #expect(signs.contents(of: place) != calendars)
        test.finish(.tap(.attendance(.month)))
        #expect(try drawing(in: window).contents(of: place) == calendars)
    }

    @Test(arguments: WideWindow.allCases)
    func `the calendar on the strip has a line below its name`(window: WideWindow) throws {
        window.open(test)
        let place = CGRect(test.measures.others)
        let before = try drawing(in: window)
        let calendar = try #require(test.lineup(of: try test.figures())?.figures.first)
        test.finish(calendar.step)
        let line = try drawing(in: window)
        // It is the only change that is as wide as a name.
        let rows = (Int(place.minY)..<Int(place.maxY))
            .filter { top in
                let row = CGRect(x: place.minX, y: Double(top), width: place.width, height: 1)
                return zip(line.contents(of: row), before.contents(of: row))
                    .count { $0 < 60 && $1 > 200 } > 20
            }
        #expect(!rows.isEmpty && rows.count <= 2)
    }

    @Test
    func `a page that gets narrow has the short name of a month before its hours`() throws {
        WideWindow.page.open(test)
        test.finish(.hours(Day(16, in: Month(9, of: 2_026))))
        let (month, pose) = (
            try test.figures().month, test.session.screen.pose(at: test.clock.now),
        )
        let names = [640.0, 700]
            .map { width in
                let room = Room(size: Size(width: width, height: 600), hasTitleBar: true)
                let place = PeriodPlace(
                    heights: room.heights(pose).month,
                    columns: room.columns(pose, of: .month),
                    space: room.space(pose, of: .month),
                    text: 1,
                    commute: room.placeOfCommute(in: .month, pose),
                )
                return PeriodWords(of: month, nil, in: place, test.session.widths).name
            }
        #expect(names == ["Sep", "September"])
    }

    @Test(arguments: WideWindow.allCases)
    func `a line parts what stands side by side, also with nothing open`(window: WideWindow) {
        #expect(test.session.frames(at: test.clock.now).isEmpty)
        window.open(test)
        #expect(test.session.frames(at: test.clock.now).count == 1)
        test.finish(.tap(.hours(.month)))
        #expect(test.session.frames(at: test.clock.now).count == 2)
    }

    @Test(arguments: WideWindow.allCases)
    func `the title of the days on site goes as far aside as their sign needs`(
        window: WideWindow
    ) {
        window.open(test)
        #expect(test.measures.besideSign == 0)
        test.finish(.tap(.attendance(.week)))
        #expect(test.measures.besideSign == HomeDesign.Week.titleMoves)
    }
}
