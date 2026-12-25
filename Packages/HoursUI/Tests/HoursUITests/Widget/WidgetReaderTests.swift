import Foundation
import HoursCore
import HoursScreen
import Testing
import WidgetKit

@testable import HoursUI

@Suite("What a widget shows and when")
struct WidgetReaderTests {
    private static let wednesday = Day(14, in: Month(10, of: 2_026))

    @Test
    func `the first page has the figures of now`() async throws {
        let reader = try WidgetReader(on: Self.wednesday)
        let first = try #require(await reader.timeline(.small).entries.first)
        #expect(first.date == reader.now().time)
        #expect(first.page.text == "This week 41.3 / 40")
        #expect(first.page.note == nil && first.page.age == nil)
    }

    @Test
    func `the system may look again after half an hour`() async throws {
        let reader = try WidgetReader(on: Self.wednesday)
        let policy = await reader.timeline(.small).policy
        #expect(policy == .after(reader.now().time + 1_800))
    }

    @Test
    func `a new week comes without another look`() async throws {
        let reader = try WidgetReader(on: Self.wednesday)
        let entries = await reader.timeline(.medium).entries
        let monday = reader.now().clock.start(of: Self.wednesday.advanced(by: 5))
        let next = try #require(entries.first { $0.date == monday })
        #expect(next.page.rows.first?.name.dates == "19 – 25 Oct")
        #expect(next.page.age != nil)
    }

    @Test
    func `until the first look there are names and no figure`() throws {
        let page = try WidgetReader(on: Self.wednesday).placeholder(.medium).page
        #expect(page.rows.map(\.name.title) == ["This week", "October", "2026"])
        #expect(page.rows.allSatisfy { $0.hours.actual.content == nil })
    }

    @Test
    func `without access there is a cause and no number`() async throws {
        let reader = try WidgetReader(on: Self.wednesday, access: .denied)
        for form in WidgetPage.Form.allCases {
            let page = try #require(await reader.timeline(form).entries.first).page
            #expect(page.rows.isEmpty && page.note?.short == "No access")
        }
    }
}
