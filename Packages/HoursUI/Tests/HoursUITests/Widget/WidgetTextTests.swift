import CoreGraphics
import Foundation
import HoursCore
import HoursScreen
import SwiftUI
import Testing
import WidgetKit

@testable import HoursUI

@MainActor
@Suite("Every text of a widget is complete")
struct WidgetTextTests {
    /// The sizes of the medium widget that have different widths for its texts.
    nonisolated private static let mediumSizes = [
        (292, 141), (329, 155), (338, 158), (364, 170),
    ]
    /// The sizes of the large widget, which is arranged in nearly the same width in all of them.
    nonisolated private static let largeSizes = [
        (321, 324), (329, 345), (364, 382), (378, 394),
    ]
    private static let today = Day(14, in: Month(10, of: 2_026))

    /// Returns a reader that finds some calendars no longer, for somebody who uses days on site or
    /// for somebody who does not.
    private static func reader(
        without roles: [CalendarRole],
        region: String = "en_GB",
        countsDaysOnSite: Bool = true,
        weeksBack: Int? = nil,
    ) throws -> WidgetReader {
        try WidgetReader(on: today, region: region, weeksBack: weeksBack) { settings in
            settings.countDaysOnSite(countsDaysOnSite)
            for role in roles {
                let title = role == .work ? "Office" : "US Holidays of \(role.rawValue)"
                let gone = CalendarDescription(title: title, account: "Cloud")
                settings.assign(role, to: gone, at: .distantFuture)
            }
        }
    }

    /// Returns whether a text is cut off, which is seen by the place of its “…”.
    private func isCut(_ page: WidgetPage, _ shape: WidgetShape, _ size: (Int, Int)) -> Bool {
        let drawings = [Text.TruncationMode.head, .tail]
            .map { mode in
                Drawing(
                    of: WidgetView(page: page, shape: shape).truncationMode(mode),
                    on: shape.isOnWallpaper ? .gray : .white,
                    width: size.0,
                    height: size.1,
                )
                .contents(of: CGRect(x: 0, y: 0, width: size.0, height: size.1))
            }
        return drawings[0] != drawings[1]
    }

    @Test(arguments: ["en_GB", "en_US"], mediumSizes)
    func `the medium widget has room for every age`(region: String, size: (Int, Int)) async throws {
        for uses in [true, false] {
            let reader = try Self.reader(without: [], region: region, countsDaysOnSite: uses)
            let entries = await reader.timeline(.medium).entries
            let pages = Dictionary(grouping: entries.map(\.page), by: \.age?.text)
            // Without an age, from the same day, from another day of the week, and with a date.
            #expect(pages.count == 4)
            for page in pages.values.compactMap(\.first) { #expect(!isCut(page, .medium, size)) }
        }
    }

    @Test(arguments: [[], [.vacation], [.vacation, .holidays], [.work]] as [[CalendarRole]])
    func `no missing calendar cuts a text`(roles: [CalendarRole]) async throws {
        let reader = try Self.reader(without: roles)
        for uses in [true, false] {
            let medium = try Self.reader(without: roles, countsDaysOnSite: uses)
            for entry in await medium.timeline(.medium).entries.prefix(4) {
                for size in Self.mediumSizes { #expect(!isCut(entry.page, .medium, size)) }
            }
        }
        for form in [WidgetPage.Form.small, .month] {
            for entry in await reader.timeline(form).entries.prefix(4) {
                for side in [141, 158, 170] { #expect(!isCut(entry.page, .small, (side, side))) }
            }
        }
    }

    @Test(
        arguments: ["en_GB", "de_DE"],
        [[], [.vacation], [.commute], [.vacation, .holidays], [.work]] as [[CalendarRole]],
    )
    func `the Lock Screen has room for all texts`(
        region: String,
        roles: [CalendarRole],
    ) async throws {
        for uses in [true, false] {
            let reader = try Self.reader(without: roles, region: region, countsDaysOnSite: uses)
            for form in [WidgetPage.Form.lockScreen, .roundMonth, .roundWeek] {
                let page = try #require(await reader.timeline(form).entries.first).page
                for side in [60, 76] { #expect(!isCut(page, .circle, (side, side))) }
            }
            let page = try #require(await reader.timeline(.rectangle).entries.first).page
            for size in [(158, 60), (172, 76)] { #expect(!isCut(page, .rectangle, size)) }
        }
    }

    @Test(
        arguments: ["en_GB", "en_US"],
        [[], [.vacation, .holidays], [.work]] as [[CalendarRole]],
    )
    func `the large widget has room for all its texts`(
        region: String,
        roles: [CalendarRole],
    ) async throws {
        let cases: [(usesDaysOnSite: Bool, weeksBack: Int?)] = [
            (true, nil), (true, 1), (false, nil),
        ]
        for (uses, weeksBack) in cases {
            let reader = try Self.reader(
                without: roles,
                region: region,
                countsDaysOnSite: uses,
                weeksBack: weeksBack,
            )
            for entry in await reader.timeline(.large).entries.prefix(4) {
                for size in Self.largeSizes { #expect(!isCut(entry.page, .large, size)) }
            }
        }
    }

    @Test(arguments: [72, 76])
    func `the cause in a circle breaks between its words`(side: Int) async throws {
        let reader = try Self.reader(without: [.vacation, .holidays])
        let page = try #require(await reader.timeline(.roundMonth).entries.first).page
        #expect(page.glance == nil && page.note?.short == "Calendars missing")
        let view = CircleView(
            page: page,
            size: CGSize(width: side, height: side),
            grid: PixelGrid(density: 1),
        )
        .environment(\.palette, TonePalette(.light, .standard))
        let drawing = Drawing(of: view, on: .white, width: side, height: side)
        let widths = [side / 2 - 16, side / 2]
            .map { top in
                let line = (0..<side)
                    .filter { left in
                        drawing.isPainted(in: CGRect(x: left, y: top, width: 1, height: 16))
                    }
                return (line.last ?? 0) - (line.first ?? 0)
            }
        // “Calendars” is wider than “missing”, but “Calendar” is not wider than “s missing”.
        #expect(widths[0] > widths[1] + 8 && widths[1] > 40)
    }

    @Test(arguments: [(CalendarRole.work, 120), (.vacation, 180)])
    func `the line above the time has more words if it has room`(
        role: CalendarRole,
        narrow: Int,
    ) async throws {
        let reader = try Self.reader(without: [role])
        let page = try #require(await reader.timeline(.lockScreen).entries.first).page
        let long = try #require(page.longText)
        #expect(page.text != long)
        for (width, text) in [(300, long), (narrow, page.text)] {
            let view = WidgetView(page: page, shape: .line)
            // The system gets the text itself and not a box around it.
            let words = Text(verbatim: text)
            let drawings = [
                Drawing(of: view, on: .white, width: width, height: 30),
                Drawing(of: words, on: .white, width: width, height: 30),
            ]
            let all = CGRect(x: 0, y: 0, width: width, height: 30)
            #expect(drawings[0].contents(of: all) == drawings[1].contents(of: all))
            #expect(drawings[1].isPainted(from: 0, to: width))
        }
    }

    @Test
    func `[SR-3c8e16507705/AK-mcn6] the largest text changes no widget`() async throws {
        let reader = try Self.reader(without: [])
        let cases: [(form: WidgetPage.Form, shape: WidgetShape)] = [
            (.small, .small), (.month, .small), (.medium, .medium), (.large, .large),
            (.rectangle, .rectangle), (.lockScreen, .circle), (.roundMonth, .circle),
            (.roundWeek, .circle),
        ]
        for (form, shape) in cases {
            let size =
                switch shape {
                case .small: (158, 158)
                case .medium: (338, 158)
                case .large: (364, 382)
                case .rectangle: (158, 60)
                case .circle, .line: (60, 60)
                }
            let page = try #require(await reader.timeline(form).entries.first).page
            #expect(!isCut(page, shape, size))
            let drawings = [DynamicTypeSize.large, .accessibility5]
                .map { text in
                    Drawing(
                        of: WidgetView(page: page, shape: shape)
                            .environment(\.dynamicTypeSize, text),
                        on: shape.isOnWallpaper ? .gray : .white,
                        width: size.0,
                        height: size.1,
                    )
                    .contents(of: CGRect(x: 0, y: 0, width: size.0, height: size.1))
                }
            #expect(drawings[0] == drawings[1], "\(form)")
        }
    }
}
