import CoreGraphics
import Foundation
import HoursCore
import HoursDevice
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("Where a finger opens a figure")
struct BoxTests {
    private static let steps = [Period.Unit.week, .month, .year]
        .flatMap { [Step.tap(.hours($0)), .tap(.attendance($0))] }

    @Test
    func `the boxes leave no gap between the figures`() async throws {
        let test = try TestSession()
        await test.follow()
        let boxes = test.measures.boxes(of: try test.figures())
        #expect(boxes.map(\.id) == Self.steps)
        #expect(boxes.allSatisfy { $0.box.height >= 44 && $0.box.width >= 44 })
        for column in [stride(from: 0, to: 6, by: 2), stride(from: 1, to: 6, by: 2)] {
            let rows = column.map { boxes[$0].box }
            #expect(zip(rows, rows.dropFirst()).allSatisfy { $0.maxY == $1.minY })
        }
        #expect(boxes[0].box.maxX == boxes[1].box.minX)
    }

    @Test
    func `without days on site the hours have the whole width`() async throws {
        let test = try TestSession { settings in
            let title = EventTitle("Office commute")
            settings.select(title, in: .commute, isSelected: false, at: .now)
        }
        await test.follow()
        let figures = try test.figures()
        #expect(!figures.hasDaysOnSite && figures.onSite(beside: figures.month) == nil)
        let boxes = test.measures.boxes(of: figures)
        #expect(boxes.map(\.id) == [Self.steps[0], Self.steps[2], Self.steps[4]])
        #expect(boxes.allSatisfy { $0.box.minX == 8 && $0.box.maxX == 432 })
    }

    @Test
    func `a missing calendar takes the days on site away and leaves room for its word`()
        async throws
    {
        let test = try TestSession { settings in
            let gone = CalendarDescription(title: "Days off", account: "Cloud")
            settings.assign(.vacation, to: gone, at: .now)
        }
        await test.follow()
        let figures = try test.figures()
        // The person uses days on site, but nothing can be said about them now.
        #expect(figures.week.onSite != nil && !figures.hasDaysOnSite)
        let measures = test.measures
        let boxes = measures.boxes(of: figures)
        #expect(boxes.count == 3)
        #expect(abs(boxes[0].box.maxY - (measures.heights.line + 14)) < 0.001)
        #expect(boxes[0].box.maxY < boxes[1].box.minY)
    }

    @Test
    func `with the week open its box ends above the days`() async throws {
        let test = try TestSession()
        await test.follow()
        test.finish(.tap(.hours(.week)))
        let measures = test.measures
        let boxes = measures.boxes(of: try test.figures())
        #expect(abs(boxes[0].box.maxY - (measures.heights.figure + 15)) < 0.001)
    }
}
