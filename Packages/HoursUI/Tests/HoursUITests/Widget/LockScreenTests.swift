import CoreGraphics
import HoursCore
import HoursScreen
import SwiftUI
import Testing
import WidgetKit

@testable import HoursUI

@MainActor
@Suite("The widgets of the Lock Screen")
struct LockScreenTests {
    private static let today = Day(14, in: Month(10, of: 2_026))

    /// Draws the first page of a widget, in black on white.
    private func drawing(
        _ shape: WidgetShape,
        _ form: WidgetPage.Form,
        size: CGSize,
        countsDaysOnSite: Bool = true,
        without role: CalendarRole? = nil,
    ) async throws -> Drawing {
        let reader = try WidgetReader(on: Self.today) { settings in
            settings.countDaysOnSite(countsDaysOnSite)
            let gone = CalendarDescription(title: "Gone", account: "Cloud")
            if let role { settings.assign(role, to: gone, at: .distantFuture) }
        }
        let page = try #require(await reader.timeline(form).entries.first).page
        return Drawing(
            of: WidgetView(page: page, shape: shape).environment(\.colorScheme, .light),
            on: .white,
            width: Int(size.width),
            height: Int(size.height),
        )
    }

    @Test(arguments: [(158, 60), (172, 76)])
    func `the rectangle has three lines that keep their distance`(
        width: Int,
        height: Int,
    ) async throws {
        let size = CGSize(width: width, height: height)
        let drawing = try await drawing(.rectangle, .rectangle, size: size)
        let middle = height / 2
        // The feet of “This week” and “On site”, and the empty rows around the days.
        let feet = drawing.feet(from: 2, to: 30)
        #expect(feet.contains { abs($0 - (middle - 16)) <= 1 })
        #expect(feet.last.map { abs($0 - (middle + 29)) <= 1 } == true)
        #expect(
            drawing.isPainted(in: CGRect(x: width - 30, y: middle + 18, width: 28, height: 11))
        )
        #expect(!drawing.isPainted(in: CGRect(x: 2, y: middle - 11, width: 60, height: 4)))
        #expect(!drawing.isPainted(in: CGRect(x: 2, y: middle + 11, width: 60, height: 4)))
    }

    @Test
    func `without days on site the rectangle keeps its two lines`() async throws {
        let size = CGSize(width: 172, height: 76)
        let drawing = try await drawing(
            .rectangle,
            .rectangle,
            size: size,
            countsDaysOnSite: false,
        )
        #expect(drawing.feet(from: 2, to: 30).first.map { abs($0 - 24) <= 1 } == true)
        #expect(!drawing.isPainted(in: CGRect(x: 0, y: 67, width: 172, height: 9)))
    }

    @Test(arguments: [CalendarRole.vacation, .commute], [true, false])
    func `the rectangle has the cause in its third line`(
        role: CalendarRole,
        countsDaysOnSite: Bool,
    ) async throws {
        let drawing = try await drawing(
            .rectangle,
            .rectangle,
            size: CGSize(width: 158, height: 60),
            countsDaysOnSite: countsDaysOnSite,
            without: role,
        )
        let feet = drawing.feet(from: 2, to: 30)
        #expect(feet.contains { abs($0 - 14) <= 1 })
        #expect(feet.last.map { abs($0 - 59) <= 1 } == true)
        // No rate stands at the right of it.
        #expect(!drawing.isPainted(in: CGRect(x: 130, y: 48, width: 28, height: 12)))
    }

    @Test(arguments: [60, 76])
    func `the round widget of the week has the cause below its hours`(side: Int) async throws {
        let size = CGSize(width: side, height: side)
        let whole = try await drawing(.circle, .lockScreen, size: size)
        let drawing = try await drawing(.circle, .lockScreen, size: size, without: .vacation)
        let middle = side / 2
        let hours = CGRect(x: 0, y: 0, width: side, height: middle - 3)
        #expect(drawing.contents(of: hours) == whole.contents(of: hours))
        // The feet of “Calendar” and of “missing”, whose last letter reaches below its line.
        let feet = drawing.feet(from: middle - 20, to: middle + 10).filter { $0 > middle }
        #expect(feet.contains { abs($0 - (middle + 10)) <= 1 })
        #expect(feet.contains { abs($0 - (middle + 26)) <= 1 })
    }

    @Test(arguments: [
        (WidgetPage.Form.roundMonth, [35, 56]), (.roundWeek, [27, 43, 59]),
    ])
    func `a round widget has a line for each period`(
        form: WidgetPage.Form,
        feet: [Int],
    ) async throws {
        for uses in [true, false] {
            let drawing = try await drawing(
                .circle,
                form,
                size: CGSize(width: 60, height: 60),
                countsDaysOnSite: uses,
            )
            // The letters stand at the left, and the word above them in the middle.
            let found = drawing.feet(from: 3, to: 14).suffix(feet.count)
            #expect(found.count == feet.count)
            #expect(zip(found, feet).allSatisfy { abs($0 - $1) <= 1 })
            #expect(drawing.isPainted(in: CGRect(x: 20, y: 3, width: 20, height: 8)))
        }
    }

    @Test
    func `a round widget has nothing behind it`() async throws {
        let size = CGSize(width: 60, height: 60)
        for form in [WidgetPage.Form.lockScreen, .roundMonth, .roundWeek] {
            let drawing = try await drawing(.circle, form, size: size)
            #expect(drawing.foot > 0)
            #expect(!drawing.isPainted(in: CGRect(x: 0, y: 26, width: 2, height: 8)))
            #expect(!drawing.isPainted(in: CGRect(x: 20, y: 0, width: 20, height: 2)))
        }
    }
}
