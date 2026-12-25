import CoreGraphics
import HoursCore
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("The frame around what is open")
struct FrameTests {
    private static let month = Step.tap(.hours(.month))
    private static let year = Step.tap(.hours(.year))

    private static func calendar(_ unit: Period.Unit) -> Place.Open {
        .other(CalendarID("training"), unit)
    }

    @Test
    func `the frame travels only from one open figure to another`() {
        let start = FrameTrail().followed(by: nil)
        #expect(start.figure == nil && !start.isOpen)
        let opened = start.followed(by: Self.month)
        #expect(opened.isOpen && !opened.travels)
        #expect(opened.followed(by: Self.month) == opened)
        let next = opened.followed(by: Self.year)
        #expect(next.figure == Self.year && next.travels)
        // While it closes, the frame stays where it was.
        let closed = next.followed(by: nil)
        #expect(closed.figure == Self.year && !closed.isOpen && !closed.travels)
        #expect(!closed.followed(by: Self.month).travels)
    }

    @Test
    func `what lies below a list keeps its frame`() {
        #expect(Place.Open.hours(.year).framedFigure == Self.year)
        #expect(Place.Open.remaining.framedFigure == .tap(.attendance(.month)))
        #expect(Place.Open.others(.month).framedFigure == Self.month)
        #expect(Self.calendar(.year).framedFigure == Self.year)
        #expect(Self.calendar(.week).framedFigure == nil)
        #expect(Place.Open.settings(nil).framedFigure == nil)
    }

    @Test(arguments: [Period.Unit.week, .month, .year])
    func `the frames of a row meet at the line between them`(unit: Period.Unit) throws {
        let measures = try TestSession().measures
        let hours = try #require(measures.frame(of: .tap(.hours(unit))))
        let rate = try #require(measures.frame(of: .tap(.attendance(unit))))
        #expect(hours.minX == 8 && hours.maxX == rate.minX && rate.maxX == 432)
        #expect(hours.minY == rate.minY && hours.maxY <= measures.heights.strip)
        #expect(measures.frame(of: .today) == nil)
        #expect(measures.frame(of: .tap(.settings(nil))) == nil)
    }
}
