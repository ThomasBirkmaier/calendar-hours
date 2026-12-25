import CoreGraphics
import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The room at the head of the week")
struct WeekHeadTests {
    private static let difference = "−19.1"

    private let test: TestSession

    init() async throws {
        test = try TestSession()
        await test.follow()
    }

    /// Returns the measures on a narrow screen with large text.
    private func measures() -> HomeMeasures {
        let room = Room(size: Size(width: 375, height: 667), text: 1.2)
        test.session.adapt(to: room, reducesMotion: false)
        return HomeMeasures(of: test.session.screen, at: test.clock.now, text: 1.2, density: 2)
    }

    /// Draws everything above the strip while the days on site of the week are open or close.
    private func drawing() throws -> Drawing {
        let picture = HomePicture(
            figures: try test.figures(),
            week: try test.drawing(),
            frames: [],
            isAtRest: false,
            openRate: .tap(.attendance(.week)),
            measures: test.measures,
            meter: nil,
        )
        return Drawing(of: picture, on: .white, width: 440, height: 860)
    }

    @Test
    func `the hours leave the difference its room, and only while the week is open`() {
        let end = measures().columns.hours
        #expect(measures().endOfHours(end, before: Self.difference) == end)
        test.finish(.tap(.hours(.week)))
        let open = measures()
        let size = HomeDesign.Size.name * 1.2
        let width = SystemFont.width(of: Self.difference, size: size, weight: .regular)
        let room = open.endOfDifference - open.endOfHours(end, before: Self.difference)
        #expect(room > width + 7.99)
        #expect(open.endOfHours(end, before: nil) == end)
    }

    @Test
    func `the name of an open week ends before the frame`() {
        #expect(measures().endOfName == measures().columns.right)
        test.finish(.tap(.hours(.week)))
        #expect(measures().endOfName <= measures().columns.line - 10)
        #expect(measures().endOfDifference < measures().columns.line)
    }

    @Test
    func `the dates make room for the frame of the days on site until it has gone`() throws {
        let foot = test.measures.heights.headline
        let dates = CGRect(x: 100, y: foot - 11, width: 90, height: 11)
        #expect(try drawing().isPainted(in: dates))
        test.finish(.tap(.attendance(.week)))
        #expect(try !drawing().isPainted(in: dates))
        test.session.take(.tap(.attendance(.week)))
        test.clock.go(on: 0.04)
        #expect(test.measures.share > HomeDesign.Week.datesGo.upperBound)
        #expect(try !drawing().isPainted(in: dates))
        test.rest()
        #expect(try drawing().isPainted(in: dates))
    }

    @Test
    func `the title of the days on site moves for its chevron as far as the frame has come`() throws
    {
        let foot = test.measures.heights.headline
        let end = test.measures.columns.right
        let chevron = CGRect(x: end - 9, y: foot - 11, width: 10, height: 11)
        let gap = CGRect(x: end - 13, y: foot - 11, width: 2, height: 11)
        #expect(try drawing().isPainted(in: gap))
        test.finish(.tap(.attendance(.week)))
        #expect(try !drawing().isPainted(in: gap))
        #expect(try drawing().isPainted(in: chevron))
    }
}
