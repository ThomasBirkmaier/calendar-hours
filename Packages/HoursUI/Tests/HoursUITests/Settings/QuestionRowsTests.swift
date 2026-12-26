import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The rows of a question", .timeLimit(.minutes(1)))
struct QuestionRowsTests {
    private static let width = 362

    private let test: TestSession

    /// The questions of invented settings in which nobody has chosen a title for the commute.
    init() async throws {
        test = try TestSession(on: Day(14, in: Month(10, of: 2_026))) { settings in
            settings.select(
                EventTitle("Office commute"),
                in: .commute,
                isSelected: false,
                at: .distantFuture,
            )
        }
        await test.follow()
    }

    /// Returns how high a question is drawn.
    private func height(of question: QuestionPage) -> Double {
        let view = QuestionView(
            question: question,
            explanation: question.explanation,
            formats: test.session.formats,
        ) { _ in
            Issue.record("Nobody taps while something is drawn.")
        }
        let renderer = ImageRenderer(content: view.frame(width: Double(Self.width)))
        var height = 0.0
        renderer.render { size, _ in height = size.height }
        return height
    }

    @Test(arguments: [Place.Question.calendars(.work), .titles(.commute), .titles(.holidays)])
    func `the counted rows fill the question`(kind: Place.Question) throws {
        let question = try test.ask(kind)
        let rows = QuestionRows(question, explanation: question.explanation, scale: 1, .touch)
        let whole = height(of: question)
        let last = rows.start(in: whole) + Double(rows.count) * rows.height + 14
        // Hairlines between the rows are what is left.
        #expect(whole - last >= 0 && whole - last < Double(rows.count))
    }

    @Test
    func `the explanation stands above the first title`() throws {
        let question = try test.ask(.titles(.commute))
        let rows = QuestionRows(question, explanation: question.explanation, scale: 1, .touch)
        #expect(rows.texts == 1 && rows.height == 44)
        #expect(rows.start(in: height(of: question)) > 4 + 16)
    }

    @Test
    func `with small text the rows stay as high as a finger needs`() throws {
        let question = try test.ask(.calendars(.work))
        #expect(
            QuestionRows(question, explanation: question.explanation, scale: 0.8, .touch).height
                == 44
        )
        #expect(
            QuestionRows(question, explanation: question.explanation, scale: 1.2, .touch).height
                == 44 * 1.2
        )
    }
}
