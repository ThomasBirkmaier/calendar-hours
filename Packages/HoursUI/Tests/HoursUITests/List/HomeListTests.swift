import CoreGraphics
import Foundation
import HoursCore
import HoursDevice
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The list for large text")
struct HomeListTests {
    private static let width = 390
    private static let height = 2_600

    private let test: TestSession

    init() throws {
        test = try TestSession()
    }

    /// Fails, because nobody taps while a list is drawn.
    private static func isNotTapped(_ tap: Tap) {
        Issue.record("Nobody has asked for \(tap).")
    }

    /// Returns how high a part of the list is.
    private static func height(of part: some View) throws -> Int {
        let stack = VStack(alignment: .leading, spacing: 0) { part }
        let renderer = ImageRenderer(content: stack.frame(width: Double(width)))
        return try #require(renderer.cgImage).height
    }

    /// Returns the list with some figures.
    private func list(of figures: HomeFigures) -> HomeList {
        HomeList(
            figures: figures,
            unit: test.session.screen.place.unit,
            strip: test.session.strip,
            formats: test.session.formats,
            take: Self.isNotTapped,
        )
    }

    /// Draws the list as it is now, without its buttons of glass.
    private func drawing() throws -> Drawing {
        Drawing(
            of: list(of: try test.figures()).content,
            on: .white,
            width: Self.width,
            height: Self.height,
        )
    }

    /// Returns how high the week, the month and the year are in the list now.
    private func heights() throws -> [Int] {
        let list = list(of: try test.figures())
        return try [
            Self.height(of: list.week), Self.height(of: list.month), Self.height(of: list.year),
        ]
    }

    @Test(arguments: [Period.Unit.week, .month, .year])
    func `what opens comes out below its figure`(unit: Period.Unit) async throws {
        await test.follow()
        let index = try #require([.week, .month, .year].firstIndex(of: unit))
        let (rest, closed) = try (drawing(), heights())
        for open in [Place.Open.hours(unit), .attendance(unit)] {
            test.finish(.tap(open))
            // At least three rows for a finger come out, and nowhere else.
            let growth = try zip(heights(), closed).map { $0 - $1 }
            #expect(growth.enumerated().allSatisfy { ($1 >= 3 * 44) == ($0 == index) })
            test.finish(.back)
        }
        // What stands above the hours and the hours themselves stay as they are.
        test.finish(.tap(.hours(unit)))
        let opened = try drawing()
        let top = closed.prefix(index).reduce(0, +)
        #expect((0..<top + 44).allSatisfy { opened.contents(of: $0) == rest.contents(of: $0) })
    }

    @Test
    func `a calendar shows its events below it`() async throws {
        await test.follow()
        let rest = try drawing()
        let calendar = try #require(test.figures().others?.all.first)
        test.finish(calendar.step)
        #expect(try drawing().foot > rest.foot)
    }

    @Test
    func `a missing calendar stands above everything else`() async throws {
        let gone = try TestSession { settings in
            let calendar = CalendarDescription(title: "Days off", account: "Cloud")
            settings.assign(.vacation, to: calendar, at: .now)
        }
        await gone.follow()
        let figures = try gone.figures()
        guard case .cause(let cause) = figures.week.note else {
            Issue.record("Something has to be missing.")
            return
        }
        let drawing = Drawing(
            of: list(of: figures).content,
            on: .white,
            width: Self.width,
            height: Self.height,
        )
        let lines = CauseLines(cause: cause, take: Self.isNotTapped)
            .padding(.horizontal, ListDesign.side)
        let alone = Drawing(of: lines, on: .white, width: Self.width, height: Self.height)
        #expect(alone.foot > 44)
        #expect((0..<alone.foot).allSatisfy { alone.contents(of: $0) == drawing.contents(of: $0) })
    }

    @Test
    func `notices stand below everything else`() async throws {
        await test.follow()
        let later = try SettingsDocument.later()
        let noticed = try TestSession { $0 = $0.merged(with: later) }
        await noticed.follow()
        #expect(try test.figures().notices.isEmpty)
        #expect(try noticed.figures().notices == [.updateNeeded])
        let rest = try drawing()
        let view = list(of: try noticed.figures()).content
        let long = Drawing(of: view, on: .white, width: Self.width, height: Self.height)
        #expect(long.foot > rest.foot + 20)
        #expect((0..<rest.foot).allSatisfy { long.contents(of: $0) == rest.contents(of: $0) })
    }

    @Test
    func `the settings stand above the figures`() async throws {
        await test.follow()
        let rest = try drawing()
        test.finish(.tap(.settings(nil)))
        let page = try #require(test.page)
        let lines = SettingsLines(
            page: page,
            formats: test.session.formats,
            take: Self.isNotTapped,
        )
        .padding(.horizontal, ListDesign.side)
        let alone = Drawing(of: lines, on: .white, width: Self.width, height: Self.height)
        let opened = try drawing()
        #expect(alone.foot >= page.sentences.count * 44 - 20)
        #expect((0..<alone.foot).allSatisfy { alone.contents(of: $0) == opened.contents(of: $0) })
        #expect(opened.foot > rest.foot)
    }
}
