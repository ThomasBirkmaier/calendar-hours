import CoreGraphics
import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The questions of the settings", .timeLimit(.minutes(1)))
struct QuestionViewTests {
    private static let width = 400
    private static let height = 700

    private let test: TestSession

    init() async throws {
        test = try TestSession(on: Day(14, in: Month(10, of: 2_026)))
        await test.follow()
    }

    /// Fails, because nobody taps while something is drawn.
    private static func isNotTapped(_ tap: Tap) {
        Issue.record("Nobody has asked for \(tap).")
    }

    private func drawing(of question: QuestionPage) -> Drawing {
        let view = QuestionView(
            question: question,
            explanation: question.explanation,
            formats: test.session.formats,
            take: Self.isNotTapped,
        )
        return Drawing(of: view, on: .white, width: Self.width, height: Self.height)
    }

    /// Draws the sentences with the question that is open.
    private func sentences() throws -> Drawing {
        let view = SentencesView(
            page: try #require(test.page),
            line: 40,
            formats: test.session.formats,
            take: Self.isNotTapped,
            measure: nil,
        )
        return Drawing(of: view, on: .white, width: Self.width, height: Self.height)
    }

    @Test
    func `only a chosen calendar has a tick, and each has its dot`() throws {
        guard case .calendars(let page) = try test.ask(.calendars(.work)) else {
            Issue.record("The question for the work calendar is not open.")
            return
        }
        let drawing = drawing(of: .calendars(page))
        let choices = try #require(page.choices.content)
        #expect(choices.count > 2)
        for (index, choice) in choices.enumerated() {
            // With one pixel for a point, a hairline between two rows takes one more point.
            let top = 4 + 45 * Double(index) + 6
            let tick = CGRect(x: 380, y: top, width: 20, height: 34)
            #expect(drawing.isPainted(in: tick) == (choice.state == .chosen))
            let dot = CGRect(x: 2, y: top, width: 6, height: 34)
            #expect(drawing.contents(of: dot).contains { $0 < 250 })
        }
    }

    @Test
    func `each dot has the colour of its calendar`() throws {
        guard case .calendars(let page) = try test.ask(.calendars(.work)) else {
            Issue.record("The question for the work calendar is not open.")
            return
        }
        let ids = try #require(page.choices.content)
            .compactMap { choice in
                if case .device(let id) = choice.id { id } else { nil }
            }
        let black = Dictionary(uniqueKeysWithValues: ids.map { ($0, CGColor.black) })
        let view = QuestionView(
            question: .calendars(page),
            explanation: nil,
            formats: test.session.formats,
            take: Self.isNotTapped,
        )
        let drawing = Drawing(
            of: view.environment(\.calendarColors, black),
            on: .white,
            width: Self.width,
            height: Self.height,
        )
        for index in ids.indices {
            let middle = CGRect(x: 4, y: 4 + 45 * Double(index) + 20, width: 3, height: 3)
            #expect(drawing.contents(of: middle).allSatisfy { $0 < 60 })
        }
    }

    @Test
    func `the open word is filled and the words of other sentences lose their frames`() throws {
        test.finish(.tap(.settings(nil)))
        let closed = try sentences()
        _ = try test.ask(.calendars(.work))
        let open = try sentences()
        let first = CGRect(x: 0, y: 0, width: 400, height: 40)
        let dark = { (drawing: Drawing) in drawing.contents(of: first).filter { $0 < 60 }.count }
        #expect(dark(open) > 2 * dark(closed))
        // The next sentence has moved down by the question.
        #expect(open.foot > closed.foot + 3 * 44)
    }

    @Test
    func `the words of a sentence that steps back have no frames`() throws {
        test.finish(.tap(.settings(nil)))
        let sentence = try #require(test.page?.sentences.first)
        let drawing = { (isResting: Bool) in
            Drawing(
                of: SentenceView(
                    sentence: sentence,
                    isResting: isResting,
                    take: { Issue.record("Nobody has asked for \($0).") },
                    place: nil,
                )
                .padding(10),
                on: .white,
                width: Self.width,
                height: 60,
            )
        }
        // The frame begins above the letters and is the first that is painted from the top.
        let head = { (drawing: Drawing) in
            let isEmpty = { (row: Int) in drawing.contents(of: row).allSatisfy { $0 > 245 } }
            return (0..<60).prefix(while: isEmpty).count
        }
        #expect(head(drawing(true)) >= head(drawing(false)) + 3)
    }

    @Test
    func `each target has a row, and the last row adds one`() throws {
        guard case .targets(let page) = try test.ask(.targets) else {
            Issue.record("The question for the targets is not open.")
            return
        }
        let one = drawing(of: .targets(page))
        try test.press(page.addition)
        guard case .targets(let longer) = test.page?.question else {
            Issue.record("The question for the targets has closed.")
            return
        }
        #expect(longer.rows.count == page.rows.count + 1)
        let two = drawing(of: .targets(longer))
        #expect(two.foot - one.foot == 49)
    }

    @Test
    func `a goal that is off has no figure`() throws {
        guard case .goal(let page) = try test.ask(.goal) else {
            Issue.record("The question for the goal is not open.")
            return
        }
        let figure = CGRect(x: 180, y: 4, width: 130, height: 48)
        #expect(drawing(of: .goal(page)).isPainted(in: figure))
        try test.press(page.toggle)
        guard case .goal(let off) = test.page?.question else {
            Issue.record("The question for the goal has closed.")
            return
        }
        #expect(off.goal == nil && !drawing(of: .goal(off)).isPainted(in: figure))
    }
}
