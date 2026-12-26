import CoreGraphics
import HoursCore
import HoursDevice
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("Leaving other calendars out", .timeLimit(.minutes(1)))
struct OtherCalendarsTests {
    private static let width = 400
    private static let line = 40.0
    /// From the top of the question to its first row, and from one row to the next one.
    private static let (head, row) = (4.0, 45.0)

    private let test: TestSession

    init() async throws {
        test = try TestSession(on: Day(14, in: Month(10, of: 2_026)))
        await test.follow()
    }

    /// Creates a session with two clubs that have hours this year, and maybe one that has none.
    private static func clubs(withOldOne hasOldOne: Bool) async throws -> TestSession {
        let source = OfficeSource(clubs: 2)
        let noon = TestClock(.wednesday, hour: 12).now
        // Bars tell of the weeks of this year before this one.
        source.createMatch("Match", at: noon - 7 * 86_400)
        if hasOldOne { source.createClub("Old club", playingAt: noon - 300 * 86_400) }
        let session = try TestSession(source: source) { OfficeSource.choose(in: &$0) }
        await session.follow { !$0.picture.isEmpty }
        _ = try session.ask(.others)
        return session
    }

    /// Fails, because nobody taps while something is drawn.
    private static func isNotTapped(_ tap: Tap) {
        Issue.record("Nobody has asked for \(tap).")
    }

    /// Returns the darkest point of the name of a calendar in the question.
    private static func name(of place: Int, in drawing: Drawing) -> UInt8? {
        let box = CGRect(x: 22, y: head + row * Double(place) + 8, width: 50, height: 28)
        return drawing.contents(of: box).min()
    }

    /// Returns the darkest point of the bars of a calendar in the question.
    private static func bars(of place: Int, in drawing: Drawing) -> UInt8? {
        let box = CGRect(x: 230, y: head + row * Double(place) + 6, width: 90, height: 34)
        return drawing.contents(of: box).min()
    }

    /// Returns whether a calendar in the question has a tick.
    private static func hasTick(_ place: Int, in drawing: Drawing) -> Bool {
        let box = CGRect(x: 382, y: head + row * Double(place) + 6, width: 18, height: 34)
        return drawing.isPainted(in: box)
    }

    /// Returns whether a line has anything on it.
    private func hasText(_ points: [UInt8]) -> Bool { points.contains { $0 < 200 } }

    /// Returns the calendars that the question offers.
    private func choices(in other: TestSession? = nil) throws -> [CalendarChoice] {
        let open = (other ?? test).page?.question
        guard case .calendars(let page) = try #require(open) else { return [] }
        return try #require(page.choices.content)
    }

    /// Draws the open question, in which each calendar has the same grey dot.
    private func question(in other: TestSession? = nil) throws -> Drawing {
        let colors = try choices(in: other)
            .reduce(into: [CalendarID: CGColor]()) { colors, choice in
                if case .device(let id) = choice.id { colors[id] = CGColor(gray: 0.4, alpha: 1) }
            }
        let view = QuestionView(
            question: try #require((other ?? test).page?.question),
            explanation: nil,
            formats: test.session.formats,
            take: Self.isNotTapped,
        )
        .environment(\.calendarColors, colors)
        return Drawing(of: view, on: .white, width: Self.width, height: 500)
    }

    /// Returns the points of each of the lines in which the sentences stand.
    private func lines() throws -> [[UInt8]] {
        let view = SentencesView(
            page: try #require(test.page),
            line: Self.line,
            formats: test.session.formats,
            take: Self.isNotTapped,
            measure: nil,
        )
        let drawing = Drawing(of: view, on: .white, width: Self.width, height: 400)
        return (0..<10)
            .map { place in
                let top = Self.line * Double(place)
                return drawing.contents(of: CGRect(x: 0, y: top, width: 400, height: Self.line))
            }
    }

    @Test
    func `the goal keeps its line above the sentence of the other calendars`() async throws {
        test.finish(.tap(.settings(nil)))
        #expect(test.page?.sentences.map(\.id).suffix(2) == [.goal, .others])
        let before = try lines()
        // The line that ends the settings stands below the sentences.
        #expect(before.map(hasText) == (0..<10).map { $0 < 9 })
        try await test.countDaysOnSite(false)
        test.rest()
        #expect(test.page?.sentences.map(\.id).suffix(2) == [.targets, .others])
        let after = try lines()
        #expect(after.map(hasText) == (0..<10).map { $0 < 8 })
        // The last sentence has moved up to the line that was that of the goal, the end with it.
        #expect(after[6] == before[7] && after[6] != before[6] && after[5] == before[5])
        #expect(after[7] == before[8])
    }

    @Test
    func `a calendar that is left out keeps its row and stands back`() async throws {
        _ = try test.ask(.others)
        let before = try choices()
        let first = try #require(before.first)
        let all = try question()
        #expect(before.count > 2 && before.allSatisfy { $0.state == .chosen })
        test.set(first.change)
        await test.until { $0.model.document.leftOutCalendars.count == 1 }
        test.rest()
        let after = try choices()
        let one = try question()
        #expect(after.map(\.id) == before.map(\.id))
        #expect(after.map { $0.state == .leftOut } == after.map { $0.id == first.id })
        let (ink, soft) = (Self.name(of: 0, in: all), Self.name(of: 0, in: one))
        #expect(try #require(soft) > #require(ink) + 30)
        #expect(Self.name(of: 1, in: one) == Self.name(of: 1, in: all))
        #expect(before.indices.allSatisfy { Self.hasTick($0, in: all) })
        #expect(before.indices.map { Self.hasTick($0, in: one) } == before.indices.map { $0 > 0 })
        // The bars stand between the name and the hours, and only those of the first row get pale.
        #expect(
            try #require(Self.bars(of: 0, in: one)) > #require(Self.bars(of: 0, in: all)) + 30
        )
        #expect(Self.bars(of: 1, in: one) == Self.bars(of: 1, in: all))
        // The dot keeps its colour.
        let dot = CGRect(x: 1, y: Self.head + 6, width: 9, height: 34)
        #expect(all.contents(of: dot) == one.contents(of: dot))
    }

    @Test
    func `the words of a calendar without hours do not move the bars of the others`() async throws {
        let (some, more) = (
            try await Self.clubs(withOldOne: false), try await Self.clubs(withOldOne: true),
        )
        let choices = try choices(in: more)
        #expect(choices.map(\.evidence?.text) == ["2\u{202F}h", "1\u{202F}h", "none this year"])
        #expect(choices.first?.week.isEmpty == false && choices.last?.week.isEmpty == true)
        let row = CGRect(x: 0, y: Self.head, width: 400, height: Self.row - 1)
        #expect(try question(in: some).contents(of: row) == question(in: more).contents(of: row))
    }

    @Test
    func `in the question for a role a calendar without a tick does not stand back`() throws {
        _ = try test.ask(.calendars(.work))
        let states = try choices().map(\.state)
        let drawing = try question()
        #expect(states.prefix(2) == [.chosen, .open])
        #expect(Self.name(of: 0, in: drawing) == Self.name(of: 1, in: drawing))
    }
}
