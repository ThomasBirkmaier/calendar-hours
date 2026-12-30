import CoreGraphics
import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The list with the largest text", .timeLimit(.minutes(1)))
struct LargestTextTests {
    nonisolated private static let questions: [Place.Question?] = [
        nil, .calendars(.work), .calendars(.vacation), .calendars(.holidays),
        .calendars(.commute), .titles(.holidays), .titles(.sickness), .targets, .goal, .others,
    ]
    nonisolated private static let steps: [Step?] = [
        nil, .tap(.hours(.week)), .tap(.hours(.month)), .tap(.hours(.year)),
        .tap(.attendance(.week)), .tap(.attendance(.month)), .tap(.attendance(.year)),
    ]
    /// Forty letters, as long as a title can be.
    private static let title = "Review of the plan for the next quarters"

    /// Draws the list as it is now with the largest text that the system offers.
    private static func drawing(
        of test: TestSession,
        _ mode: Text.TruncationMode = .tail,
        in size: DynamicTypeSize = .accessibility5,
    ) throws -> Drawing {
        let list = HomeList(
            figures: try test.figures(),
            unit: test.session.screen.place.unit,
            strip: test.session.strip,
            formats: test.session.formats,
        ) { tap in
            Issue.record("Nobody has asked for \(tap).")
        }
        // The app reads the scale from the size of a text, which is 17 points and becomes 53.
        let scale = size == .large ? 1 : 53.0 / 17
        let view = list.content
            .environment(\.textScale, scale)
            .environment(\.signScale, ListDesign.signs(beside: scale))
            .environment(\.dynamicTypeSize, size)
            .truncationMode(mode)
        return Drawing(of: view, on: .white, width: 390, height: 16_000)
    }

    /// Returns whether the list grows with its texts and none of them ends with “…”, which is seen
    /// by its place.
    private static func isWhole(_ test: TestSession) throws -> Bool {
        let (whole, usual) = (try drawing(of: test), try drawing(of: test, in: .large))
        guard whole.foot > usual.foot * 3 / 2, whole.foot < whole.height else { return false }
        let other = try drawing(of: test, .head)
        return (0..<whole.foot).allSatisfy { whole.contents(of: $0) == other.contents(of: $0) }
    }

    @Test(arguments: steps)
    func `[SR-3c8e16507705/AK-cmvy] nothing is cut`(step: Step?) async throws {
        let test = try TestSession()
        await test.follow()
        if let step { test.finish(step) }
        #expect(try Self.isWhole(test))
    }

    @Test
    func `[SR-3c8e16507705/AK-y2xb] each event of a week is whole`() async throws {
        #expect(Self.title.count == 40)
        let source = OfficeSource()
        let days = [Weekday.monday, .tuesday, .wednesday, .thursday, .friday]
        for day in -2...2 {
            source.createWork(Self.title, at: TestClock(.wednesday, hour: 9 + day * 24).now)
        }
        let test = try TestSession(source: source) { OfficeSource.choose(in: &$0) }
        await test.follow { !$0.picture.isEmpty }
        test.rest()
        test.finish(.tap(.hours(.week)))
        for day in days {
            try test.touch(day)
            #expect(try test.figures().shownDay?.events.content?.count == 1)
            #expect(try Self.isWhole(test), "\(day)")
        }
    }

    @Test(arguments: questions)
    func `[SR-3c8e16507705/AK-tx2r] nothing is cut`(question: Place.Question?) async throws {
        let test = try TestSession { $0.countDaysOnSite(true) }
        await test.follow()
        test.finish(.tap(.settings(question)))
        #expect(test.page != nil)
        #expect(try Self.isWhole(test))
    }
}
