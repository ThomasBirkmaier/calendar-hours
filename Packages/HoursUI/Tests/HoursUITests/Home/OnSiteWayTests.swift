import CoreGraphics
import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The way of the days on site out of sight and back", .timeLimit(.minutes(1)))
struct OnSiteWayTests {
    private let test: TestSession

    /// What stands beside the hours now.
    private var column: OnSiteColumn? {
        test.session.figures(at: test.clock.now)
            .flatMap { test.session.onSite(of: $0, at: test.clock.now) }
    }

    init() async throws {
        test = try TestSession()
        await test.follow()
    }

    @Test(arguments: [nil, Step.tap(.attendance(.week)), .tap(.attendance(.month))])
    func `the last ones stay as they were until they are out of sight`(step: Step?) async throws {
        if let step { test.finish(step) }
        let last = try #require(column)
        #expect((last.month?.split != nil) == (step != nil))
        try await test.countDaysOnSite(false)
        #expect(try !test.figures().hasDaysOnSite)
        for wait in [0, 0.1, 0.2, 0.15] {
            test.clock.go(on: wait)
            #expect(test.measures.movesDaysOnSite == (wait > 0) && column == last)
        }
        test.rest()
        #expect(test.measures.onSite == 0 && column == nil)
    }

    @Test
    func `they go out to the right as one piece and are seen as strong as before`() async throws {
        let before = Drawing(of: try test.homeView(), on: .white, width: 440, height: 400)
        let (line, share) = (test.measures.columns.line, test.measures.columns.share)
        try await test.countDaysOnSite(false)
        test.clock.go(on: 0.06)
        let way = Int((test.measures.columns.line - line).rounded())
        #expect(way > 4 && way < 60)
        #expect(abs(test.measures.columns.share - share - Double(way)) < 1)
        let after = Drawing(of: try test.homeView(), on: .white, width: 440, height: 400)
        // The upright hairline and the bar beside the month.
        let row = Int(test.measures.heights.month.top) + 20
        func darkest(_ drawing: Drawing, around left: Double) -> UInt8? {
            drawing.contents(of: CGRect(x: left - 2, y: Double(row), width: 4, height: 1)).min()
        }
        let hairline = [
            darkest(before, around: line), darkest(after, around: line + Double(way)),
        ]
        #expect(hairline[0] == hairline[1] && hairline[0].map { $0 < 240 } == true)
        for middle in [test.measures.heights.line, test.measures.heights.month.top + 40] {
            let bar = CGRect(x: share + 2, y: middle - 10, width: 30, height: 20)
            let there = bar.offsetBy(dx: Double(way), dy: 0)
            let tones = (before.contents(of: bar).min(), after.contents(of: there).min())
            #expect(tones.0 == tones.1 && before.isPainted(in: bar))
        }
    }

    @Test
    func `nothing takes a finger there from the first moment on`() async throws {
        #expect(try test.boxes().count == 6)
        try await test.countDaysOnSite(false)
        let boxes = try test.boxes()
        #expect(boxes.count == 3 && boxes.allSatisfy { $0.box.minX == 8 && $0.box.maxX == 432 })
    }

    @Test
    func `the new ones come back at once`() async throws {
        let last = try #require(column)
        try await test.countDaysOnSite(false)
        test.rest()
        try await test.countDaysOnSite(true)
        #expect(test.measures.movesDaysOnSite && column == last)
        test.rest()
        #expect(!test.measures.movesDaysOnSite && column == last)
    }

    @Test
    func `without motion there is nothing on its way`() async throws {
        test.session.adapt(to: test.session.screen.room, reducesMotion: true)
        try await test.countDaysOnSite(false)
        #expect(test.measures.onSite == 0 && column == nil)
    }
}
