import HoursCore
import HoursDevice
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The titles that can be chosen", .timeLimit(.minutes(1)))
struct TitlesViewTests {
    private static let commute = EventTitle("Office commute")

    /// Returns the titles that the open question offers, or nil without one.
    private static func titles(of test: TestSession) -> TitlesPage? {
        if case .titles(let page) = test.page?.question { page } else { nil }
    }

    /// Returns the question for the titles of the commute after a change of the settings.
    private func page(_ edit: @escaping (inout SettingsDocument) -> Void) async throws -> TitlesPage
    {
        let test = try TestSession(on: Day(14, in: Month(10, of: 2_026)), edit)
        await test.follow { $0.model.reading != nil }
        _ = try test.ask(.titles(.commute))
        // The titles are known only when all calendars have been read.
        await test.until { _ in Self.titles(of: test)?.choices.content != nil }
        return try #require(Self.titles(of: test))
    }

    private func drawing(of page: TitlesPage) -> Drawing {
        let view = TitlesView(page: page) { _ in
            Issue.record("Nobody taps while something is drawn.")
        }
        return Drawing(
            of: view.fixedSize(horizontal: false, vertical: true),
            on: .white,
            width: 362,
            height: 600,
        )
    }

    @Test
    func `the explanation is never cut, and a suggested title says so below its name`()
        async throws
    {
        let page = try await page { settings in
            settings.select(Self.commute, in: .commute, isSelected: false, at: .distantFuture)
        }
        #expect(page.explanation != nil && page.choices.content?.first?.state == .suggested)
        let feet = drawing(of: page).feet(from: 0, to: 60)
        let lines = feet.prefix { $0 < 8 + 3 * 19 }.count
        #expect(lines > 1)
        // The name and the mark stand in the first row below the explanation. The letters of the
        // mark reach 3 points below its foot.
        let top = 8 + 19 * lines + 10
        #expect(feet.dropFirst(lines).prefix(2).map { $0 - top } == [20, 39])
    }

    @Test
    func `the note of a missing calendar stands above the titles`() async throws {
        let gone = CalendarDescription(title: "Hall", account: "Cloud")
        let page = try await page { $0.assign(.work, to: gone, at: .distantFuture) }
        #expect(page.note == "Calendar missing: Hall")
        let chosen = page.choices.content?.firstIndex { $0.state == .chosen }
        let rows = QuestionRows(.titles(page), scale: 1)
        #expect(rows.texts == 1 && rows.count == page.choices.content?.count)
        // Without what speaks for them, the foot of the note is that of small text.
        let drawing = drawing(of: page)
        #expect(drawing.feet(from: 0, to: 60).first.map { 25..<33 ~= $0 } == true)
        // The rows of the titles, each with a hairline above it, stand below that of the note.
        let top = 45 + 45 * Double(try #require(chosen))
        #expect(!drawing.isPainted(in: CGRect(x: 342, y: 0, width: 20, height: 43)))
        #expect(drawing.isPainted(in: CGRect(x: 342, y: top + 5, width: 20, height: 34)))
        let line = drawing.contents(of: CGRect(x: 300, y: 43, width: 20, height: 3))
        #expect(line.contains { $0 < 250 })
    }

    @Test
    func `the rows move for the explanation also when a note stays above them`() async throws {
        let gone = CalendarDescription(title: "Hall", account: "Cloud")
        let page = try await page { settings in
            settings.assign(.work, to: gone, at: .distantFuture)
            settings.select(Self.commute, in: .commute, isSelected: false, at: .distantFuture)
        }
        #expect(page.explanation != nil && page.note != nil)
        let chosen = try await self.page { $0.assign(.work, to: gone, at: .distantFuture) }
        #expect(chosen.explanation == nil && chosen.note != nil)
        let rows = [page, chosen].map { QuestionRows(.titles($0), scale: 1) }
        #expect(rows.map(\.texts) == [2, 1])
    }
}
