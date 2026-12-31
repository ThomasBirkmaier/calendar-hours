import CoreGraphics
import HoursCore
import HoursScreen
import SwiftUI
import Testing
import WidgetKit

@testable import HoursUI

@MainActor
@Suite("The widget of seven weeks")
struct SevenWeeksViewTests {
    private static let today = Day(14, in: Month(10, of: 2_026))
    private static let size = CGSize(width: 378, height: 394)
    private static let measures = WidgetMeasures(
        size: size,
        grid: PixelGrid(density: 1),
        drawn: .large,
    )

    /// Returns the first page and a drawing of it on a light ground.
    private func widget(
        weeksBack: Int? = nil,
        access: CalendarAccess = .granted,
        size: CGSize = Self.size,
        _ edit: ((inout SettingsDocument) throws -> Void)? = nil,
    ) async throws -> (page: WidgetPage, drawing: Drawing) {
        let reader = try WidgetReader(on: Self.today, access: access, weeksBack: weeksBack, edit)
        let page = try #require(await reader.timeline(.sevenWeeks).entries.first).page
        let view = WidgetView(page: page, shape: .weeks)
        return (page, draw(view, in: size))
    }

    private func draw(_ view: some View, in size: CGSize = Self.size) -> Drawing {
        Drawing(
            of: view,
            on: Color(white: 0.96),
            width: Int(size.width),
            height: Int(size.height),
        )
    }

    /// Returns the brightness in the middle of a column at some heights.
    private func column(_ index: Int, of drawing: Drawing, at levels: [Int]) -> [UInt8] {
        let middle = Int(WeeksDesign.middle(of: index, in: Self.measures))
        return levels.map { drawing.brightness(middle, $0) }
    }

    @Test(arguments: [(321, 324), (329, 345), (364, 382), (378, 394)])
    func `everything but the glass keeps its distance from the edges`(
        width: Int,
        height: Int,
    ) async throws {
        let phone = CGSize(width: width, height: height)
        // Between both lies the glass over the present week, with its shadow.
        let (above, below) = (height * 28 / 100, height * 86 / 100)
        for access in [CalendarAccess.granted, .denied] {
            let drawing = try await widget(access: access, size: phone).drawing
            #expect(drawing.foot > height * 2 / 3 && drawing.foot < height - 12)
            for left in [0, width - 12] {
                let head = CGRect(x: left, y: 0, width: 12, height: above)
                let foot = CGRect(x: left, y: below, width: 12, height: height - below)
                #expect(!drawing.isPainted(in: head) && !drawing.isPainted(in: foot))
            }
        }
    }

    @Test
    func `each week has a column that ends on the same foot and a name below it`() async throws {
        let (page, drawing) = try await widget()
        #expect(page.weeks.count == 7)
        for index in page.weeks.indices {
            let middle = WeeksDesign.middle(of: index, in: Self.measures)
            #expect(drawing.isPainted(Int(middle), 272) && !drawing.isPainted(Int(middle), 276))
            #expect(drawing.isPainted(in: CGRect(x: middle - 14, y: 282, width: 28, height: 12)))
        }
    }

    @Test
    func `[SR-edf58fbbb0eb/AK-c6kq] the days on site are darker and stand below those at home`()
        async throws
    {
        let (page, drawing) = try await widget()
        for (index, week) in page.weeks.enumerated() {
            let line = try #require(week.line)
            let boxes = ColumnBoxes(line, around: 0, on: Self.measures.grid)
            let (site, home) = (try #require(boxes.site), try #require(boxes.home))
            #expect(home.maxY < site.minY)
            let gap = Int((home.maxY + site.minY) / 2)
            let tones = column(index, of: drawing, at: [Int(site.midY), gap, Int(home.midY)])
            #expect(tones[0] + 20 < tones[2] && tones[2] < tones[1])
        }
    }

    @Test
    func `the column on the glass is the darkest, and the glass has a shadow`() async throws {
        let (page, drawing) = try await widget(weeksBack: 2)
        let index = try #require(page.weeks.firstIndex { $0.isRead })
        #expect(index == 4)
        let feet = page.weeks.indices.map { column($0, of: drawing, at: [270])[0] }
        #expect(feet[index] < 40)
        #expect(feet.indices.allSatisfy { $0 == index || feet[$0] > 100 })
        let glass = WeeksDesign.glass(over: index, in: Self.measures)
        let below = drawing.contents(
            of: CGRect(x: glass.minX + 14, y: glass.maxY + 2, width: 20, height: 1)
        )
        #expect(below.allSatisfy { $0 < 225 })
    }

    @Test
    func `[SR-edf58fbbb0eb/AK-qt8f] with more contrast the days at home are outlined`() async throws
    {
        let page = try await widget().page
        let home = try #require(page.days.firstIndex { $0.isAtHome && $0.height > 0.5 })
        let site = try #require(page.days.firstIndex { !$0.isAtHome && $0.height > 0.5 })
        let left = WeeksDesign.days(page.days.count, in: Self.measures)
        for contrast in [ColorSchemeContrast.standard, .increased] {
            let view = SevenWeeksView(page: page, measures: Self.measures)
                .environment(\.palette, TonePalette(.light, contrast))
            let drawing = draw(view)
            let inside = [home, site]
                .map { index in
                    let middle = left + Double(index) * WeeksDesign.Day.pitch + 5
                    return drawing.brightness(Int(middle), 85)
                }
            #expect((inside[0] > 235) == (contrast == .increased) && inside[1] < 100)
        }
    }

    @Test
    func `without days on site a column has one tone and the rates are gone`() async throws {
        let (page, drawing) = try await widget { $0.countDaysOnSite(false) }
        for (index, week) in page.weeks.enumerated() {
            let boxes = ColumnBoxes(try #require(week.line), around: 0, on: Self.measures.grid)
            let site = try #require(boxes.site)
            #expect(boxes.home == nil)
            let levels = [Int(site.minY) + 6, Int(site.midY), 270]
            #expect(Set(column(index, of: drawing, at: levels)).count == 1)
        }
        #expect(!drawing.isPainted(in: CGRect(x: 250, y: 22, width: 108, height: 18)))
    }

    @Test
    func `a cause takes the place of the rate`() async throws {
        let (page, drawing) = try await widget { settings in
            let gone = CalendarDescription(title: "Days off", account: "Cloud")
            settings.assign(.vacation, to: gone, at: .distantFuture)
        }
        #expect(page.note?.short == "Calendar missing" && page.glass?.rateUnit == nil)
        #expect(drawing.isPainted(in: CGRect(x: 240, y: 22, width: 118, height: 18)))
    }

    @Test
    func `the glass stays within the widget over the first and the last column`() {
        let boxes = [0, 6].map { WeeksDesign.glass(over: $0, in: Self.measures) }
        #expect(boxes[0].minX >= 7 && boxes[1].maxX <= Self.size.width - 7)
    }

    @Test
    func `without a figure there are the cause and an empty rail`() async throws {
        let (page, drawing) = try await widget(access: .denied)
        #expect(page.weeks.isEmpty)
        #expect(drawing.isPainted(in: CGRect(x: 20, y: 24, width: 200, height: 14)))
        let rail = drawing.contents(of: CGRect(x: 20, y: 273, width: 338, height: 3))
        #expect(rail.count { $0 < 225 } >= 338)
    }

    @Test
    func `what a finger touches lies side by side below the figures`() {
        let boxes = (0..<7).map { WeeksTouch.box(of: $0, in: Self.measures) }
        for (box, next) in zip(boxes, boxes.dropFirst()) {
            #expect(abs(box.maxX - next.minX) < 0.001)
        }
        #expect(boxes.allSatisfy { $0.width >= 44 && $0.minY > WeeksDesign.Head.figure })
        #expect(boxes.allSatisfy { $0.maxY < WeeksDesign.Foot.top })
        #expect(boxes[0].minX >= 0 && boxes[6].maxX <= Self.size.width)
    }
}
