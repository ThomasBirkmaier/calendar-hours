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

    /// Fails, because nobody taps while something is drawn.
    private static func isNotTapped(_ tap: Tap) {
        Issue.record("Nobody has asked for \(tap).")
    }

    /// Returns the darkest point of the name of a calendar in the question.
    private static func name(of place: Int, in drawing: Drawing) -> UInt8? {
        let box = CGRect(x: 22, y: head + row * Double(place) + 8, width: 50, height: 28)
        return drawing.contents(of: box).min()
    }

    /// Returns whether a calendar in the question has a tick.
    private static func hasTick(_ place: Int, in drawing: Drawing) -> Bool {
        let box = CGRect(x: 382, y: head + row * Double(place) + 6, width: 18, height: 34)
        return drawing.isPainted(in: box)
    }

    /// Returns the calendars that the question offers.
    private func choices() throws -> [CalendarChoice] {
        guard case .calendars(let page) = try #require(test.page?.question) else { return [] }
        return try #require(page.choices.content)
    }

    /// Draws the open question, in which each calendar has the same grey dot.
    private func question() throws -> Drawing {
        let colors = try choices()
            .reduce(into: [CalendarID: CGColor]()) { colors, choice in
                if case .device(let id) = choice.id { colors[id] = CGColor(gray: 0.4, alpha: 1) }
            }
        let view = QuestionView(
            question: try #require(test.page?.question),
            explanation: nil,
            formats: test.session.formats,
            take: Self.isNotTapped,
        )
        .environment(\.calendarColors, colors)
        return Drawing(of: view, on: .white, width: Self.width, height: 500)
    }

    /// Returns whether something is seen in each of the lines in which the sentences stand.
    private func lines() throws -> [Bool] {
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
                return drawing.isPainted(in: CGRect(x: 0, y: top, width: 400, height: Self.line))
            }
    }

    @Test
    func `the goal keeps its line above the sentence of the other calendars`() async throws {
        test.finish(.tap(.settings(nil)))
        #expect(test.page?.sentences.map(\.id).suffix(2) == [.goal, .others])
        #expect(try lines() == (0..<10).map { $0 < 8 })
        try await test.countDaysOnSite(false)
        test.rest()
        #expect(test.page?.sentences.map(\.id).suffix(2) == [.targets, .others])
        #expect(try lines() == (0..<10).map { $0 < 7 })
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
        // The dot keeps its colour.
        let dot = CGRect(x: 1, y: Self.head + 6, width: 9, height: 34)
        #expect(all.contents(of: dot) == one.contents(of: dot))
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
