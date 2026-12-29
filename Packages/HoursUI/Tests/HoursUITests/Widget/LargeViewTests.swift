import CoreGraphics
import HoursCore
import HoursScreen
import SwiftUI
import Testing
import WidgetKit

@testable import HoursUI

@MainActor
@Suite("The large widget")
struct LargeViewTests {
    private static let today = Day(14, in: Month(10, of: 2_026))
    private static let size = CGSize(width: 378, height: 394)
    /// The names of the weeks in the list and their hours.
    private static let names = CGRect(x: 18, y: 0, width: 46, height: 13)
    private static let hours = CGRect(x: 318, y: 0, width: 42, height: 13)
    /// The middles of the four weeks.
    private static let weeks = (0..<4).map { LargeDesign.middle(of: .row($0)) }

    /// Returns the first page and a drawing of it on black, which is seen where nothing is painted.
    private func widget(
        weeksBack: Int? = nil,
        access: CalendarAccess = .granted,
        size: CGSize = Self.size,
        _ edit: ((inout SettingsDocument) throws -> Void)? = nil,
    ) async throws -> (page: WidgetPage, drawing: Drawing) {
        let reader = try WidgetReader(on: Self.today, access: access, weeksBack: weeksBack, edit)
        let page = try #require(await reader.timeline(.large).entries.first).page
        let drawing = Drawing(
            of: WidgetView(page: page, shape: .large),
            on: Color(white: 0.96),
            width: Int(size.width),
            height: Int(size.height),
        )
        return (page, drawing)
    }

    @Test(arguments: [(321, 324), (329, 345), (364, 382), (378, 394)])
    func `everything but the glass keeps its distance from the edges`(
        width: Int,
        height: Int,
    ) async throws {
        let phone = CGSize(width: width, height: height)
        let part = phone.height / LargeDesign.height
        let glass = LargeDesign.glass(in: Self.size).applying(.init(scaleX: part, y: part))
        let corner = LargeDesign.Glass.corner * part
        // Beside the glass and close below it lies its shadow.
        let beside = CGRect(
            x: 8,
            y: glass.minY + corner,
            width: 6,
            height: glass.height - corner - corner,
        )
        let below = CGRect(x: 0, y: glass.maxY + 14, width: 14, height: phone.height)
        let left = [beside, below]
        let right = left.map { $0.offsetBy(dx: phone.width - $0.maxX - $0.minX, dy: 0) }
        for access in [CalendarAccess.granted, .denied] {
            let drawing = try await widget(access: access, size: phone).drawing
            #expect(drawing.foot > height * 9 / 10 && drawing.foot < height - 5)
            for edge in left + right { #expect(!drawing.isPainted(in: edge)) }
        }
    }

    @Test
    func `each week of the list has its name before its days and its hours behind them`()
        async throws
    {
        let (page, drawing) = try await widget()
        #expect(page.weeks.count == 5)
        for middle in Self.weeks {
            for column in [Self.names, Self.hours] {
                #expect(drawing.isPainted(in: column.offsetBy(dx: 0, dy: middle - 6)))
            }
            let days = CGRect(x: 74, y: middle - 6, width: 200, height: 12)
            #expect(drawing.contents(of: days).contains { $0 < 200 })
            // Even a date with two digits ends before them.
            let gap = CGRect(x: 65, y: middle - 6, width: 7, height: 13)
            #expect(!drawing.isPainted(in: gap))
        }
    }

    @Test
    func `the glass stands out, with a calm foot and a shadow below it`() async throws {
        let drawing = try await widget().drawing
        // No week of the list is seen in it.
        #expect(!drawing.isPainted(in: CGRect(x: 30, y: 166, width: 318, height: 5)))
        let shadow = drawing.contents(of: CGRect(x: 40, y: 177, width: 298, height: 1))
        let ground = drawing.contents(of: CGRect(x: 40, y: 205, width: 20, height: 1))
        #expect(shadow.allSatisfy { $0 < 215 } && ground.allSatisfy { $0 > 225 })
    }

    @Test
    func `the present week stands apart as long as another one is read`() async throws {
        // The hairline above the last week, between two rows of days.
        let line = CGRect(x: 30, y: Self.weeks[3] - 17, width: 318, height: 3)
        let present = try await widget().drawing.contents(of: line)
        let earlier = try await widget(weeksBack: 2).drawing.contents(of: line)
        let count = { (points: [UInt8]) in points.count { $0 < 225 } }
        #expect(count(present) < 20 && count(earlier) >= 318)
    }

    @Test
    func `the days of the week that is read are the same view as in the list`() async throws {
        let present = try await widget().page.weeks
        let earlier = try await widget(weeksBack: 1).page.weeks
        // So the system can move them from one place to the other.
        #expect(present[1].id == earlier[0].id && present[0].id == earlier[4].id)
        #expect(present[1].line?.blocks.map(\.id) == earlier[0].line?.blocks.map(\.id))
    }

    @Test
    func `a mark stands below today on the glass and nowhere else`() async throws {
        let (page, drawing) = try await widget()
        let line = try #require(page.weeks.first?.line)
        let marks = line.blocks.map { block in
            let middle = 20 + 304 * (block.start + block.length / 2)
            return drawing.isPainted(in: CGRect(x: middle - 4, y: 161, width: 8, height: 4))
        }
        #expect(marks == line.blocks.map { $0.id == Self.today } && marks.contains(true))
    }

    @Test
    func `without days on site the hours have the whole width`() async throws {
        let (page, drawing) = try await widget { $0.countDaysOnSite(false) }
        #expect(page.glass?.onSite == nil)
        #expect(!drawing.isPainted(in: CGRect(x: 280, y: 20, width: 80, height: 68)))
        for foot in LargeDesign.Foot.rows.map(\.foot) {
            #expect(drawing.isPainted(in: CGRect(x: 340, y: foot - 11, width: 18, height: 11)))
        }
        let upright = CGRect(x: 262, y: 345, width: 3, height: 5)
        #expect(!drawing.contents(of: upright).contains { $0 < 225 })
    }

    @Test
    func `a cause stands on the glass and takes the days on site with it`() async throws {
        let (page, drawing) = try await widget { settings in
            let gone = CalendarDescription(title: "Days off", account: "Cloud")
            settings.assign(.vacation, to: gone, at: .distantFuture)
        }
        #expect(page.note != nil && page.glass?.rateTitle == nil)
        #expect(drawing.isPainted(in: CGRect(x: 200, y: 93, width: 158, height: 12)))
        #expect(!drawing.isPainted(in: CGRect(x: 280, y: 20, width: 80, height: 60)))
    }

    @Test
    func `without a figure there are the cause and empty rails`() async throws {
        let (page, drawing) = try await widget(access: .denied)
        #expect(page.weeks.isEmpty && page.rows.isEmpty)
        #expect(drawing.isPainted(in: CGRect(x: 20, y: 22, width: 200, height: 14)))
        #expect(LargeDesign.rails.count == 7)
        for rail in LargeDesign.rails {
            let row = drawing.contents(of: CGRect(x: 20, y: rail - 1, width: 338, height: 3))
            #expect(row.count { $0 < 225 } >= 338)
        }
    }

    @Test
    func `what a finger touches lies below the glass, one week below the other`() {
        let half = LargeDesign.List.pitch / 2
        let glass = LargeDesign.glass(in: Self.size)
        #expect(Self.weeks[0] - half >= glass.maxY)
        for (week, next) in zip(Self.weeks, Self.weeks.dropFirst()) {
            #expect(week + half <= next - half)
        }
        #expect(Self.weeks[3] + half <= LargeDesign.Foot.upper)
    }
}
