import Foundation
import HoursCore
import HoursScreen
import Testing
import WidgetKit

@testable import HoursUI

@Suite("What a small widget shows of a page")
struct GlanceTests {
    private static let wednesday = Day(14, in: Month(10, of: 2_026))

    /// Returns the page of the medium widget, which has all three periods.
    private func page(
        _ edit: @escaping (inout SettingsDocument) -> Void = { _ in
            // The invented settings stay as they are.
        }
    ) async throws -> WidgetPage {
        let reader = try WidgetReader(on: Self.wednesday, edit)
        return try #require(await reader.timeline(.medium).entries.first).page
    }

    @Test
    func `the week has its hours before its target`() async throws {
        let page = try await page()
        let glance = try #require(Glance(weekOf: page))
        #expect(glance.name == "This week" && glance.subject == nil)
        #expect(glance.figure == "41.3" && glance.unit == "/ 40")
        #expect(!glance.isFaint && !glance.isWithheld)
        #expect(glance.spoken == page.spoken)
        guard case .week = glance.line else {
            Issue.record("The line does not have the days of the week.")
            return
        }
    }

    @Test
    func `the month has its rate and the days that remain`() async throws {
        let page = try await page()
        let glance = try #require(Glance(monthOf: page))
        let row = try #require(page.rows.first { $0.id == .month })
        let onSite = try #require(row.onSite)
        #expect(glance.name == "October" && glance.subject == "on site")
        #expect(glance.figure == onSite.rate.percent.text)
        #expect(glance.foot == onSite.remaining?.text)
        #expect(glance.lane?.filled == onSite.rate.part && glance.lane?.rail == 1)
        #expect(glance.lane?.target == onSite.goal)
    }

    @Test
    func `without a title for the commute the month has its hours and no word of days on site`()
        async throws
    {
        let page = try await page { settings in
            settings.select(
                EventTitle("Office commute"),
                in: .commute,
                isSelected: false,
                at: .distantFuture,
            )
        }
        let glance = try #require(Glance(monthOf: page))
        let hours = try #require(page.rows.first { $0.id == .month }).hours
        #expect(glance.figure == hours.actual.text && glance.unit == "h")
        #expect(glance.foot == hours.target.content.map { "Target \($0)" })
        #expect(glance.label == "Oct" && glance.subject == nil)
        for text in [glance.name, glance.foot, glance.label, glance.spoken] {
            #expect(text?.localizedStandardContains("site") != true)
        }
    }

    @Test
    func `a missing vacation calendar takes the place of the rate and leaves the hours`()
        async throws
    {
        let page = try await page { settings in
            let gone = CalendarDescription(title: "Days off", account: "Cloud")
            settings.assign(.vacation, to: gone, at: .distantFuture)
        }
        #expect(page.note != nil)
        #expect(Glance(monthOf: page)?.isWithheld == true)
        #expect(Glance(monthOf: page)?.spoken == "October")
        #expect(Glance(weekOf: page)?.isWithheld == false)
        #expect(Glance(weekOf: page)?.figure == "41.3")
    }

    @Test
    func `without any figure there is nothing at a glance`() async throws {
        let reader = try WidgetReader(on: Self.wednesday, access: .denied)
        let page = try #require(await reader.timeline(.medium).entries.first).page
        #expect(Glance(weekOf: page) == nil && Glance(monthOf: page) == nil)
    }
}
