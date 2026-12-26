import AppKit
import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The text above the calendars", .timeLimit(.minutes(1)))
struct KeptExplanationTests {
    private let test: TestSession

    init() async throws {
        test = try TestSession(on: Day(14, in: Month(10, of: 2_026))) { $0.countDaysOnSite(false) }
        await test.follow()
    }

    /// Gives the commute calendar its role or takes it away, and returns the question then.
    private func question(_ isSelected: Bool) async throws -> QuestionPage {
        try await test.countDaysOnSite(isSelected)
        return try #require(test.page?.question)
    }

    @Test
    func `it stays until the question closes, whatever is ticked`() async throws {
        let open = try test.ask(.calendars(.commute))
        let text = try #require(open.explanation)
        var kept = KeptExplanation()
        #expect(kept.text(of: open) == text)
        kept.keep(open)
        let ticked = try await question(true)
        #expect(ticked.explanation == nil && kept.text(of: ticked) == text)
        kept.keep(ticked)
        #expect(kept.text(of: ticked) == text)
    }

    @Test
    func `it waits for the next time when the last tick goes`() async throws {
        _ = try test.ask(.calendars(.commute))
        let ticked = try await question(true)
        var kept = KeptExplanation()
        kept.keep(ticked)
        let cleared = try await question(false)
        #expect(cleared.explanation != nil && kept.text(of: cleared) == nil)
        #expect(KeptExplanation().text(of: cleared) == cleared.explanation)
    }

    @Test
    func `as long as there is no calendar it is not yet decided`() throws {
        var kept = KeptExplanation()
        kept.keep(nil)
        kept.keep(try test.ask(.titles(.sickness)))
        #expect(kept == KeptExplanation())
        kept.keep(try test.ask(.calendars(.commute)))
        #expect(kept != KeptExplanation())
    }

    @Test
    func `it stands above the words that all calendars are in use`() async throws {
        let full = try TestSession { settings in
            for calendar in EvenCalendar.allCases where calendar != .work {
                settings.assign(.vacation, to: calendar.description, at: .now)
            }
        }
        await full.follow()
        let question = try full.ask(.calendars(.commute))
        guard case .calendars(let page) = question else {
            Issue.record("The question about the commute offers calendars.")
            return
        }
        #expect(page.choices.content?.isEmpty == true && page.note != nil)
        var kept = KeptExplanation()
        kept.keep(question)
        // It is not yet decided, because nothing can be ticked.
        #expect(kept == KeptExplanation())
        #expect(kept.text(of: question) == page.explanation && page.explanation != nil)
    }

    @Test
    func `no calendar moves with a tick`() async throws {
        func slot(_ question: QuestionPage?) -> some View {
            QuestionSlot(
                question: question,
                formats: test.session.formats,
                take: { Issue.record("Nobody has asked for \($0).") },
                measure: nil,
            )
            .frame(width: 400, height: 500, alignment: .topLeading)
            .background(.white)
            .environment(\.palette, TonePalette(.light, .standard))
            // What moves does so at once, so that it is seen.
            .transaction { $0.disablesAnimations = true }
        }
        let open = try test.ask(.calendars(.commute))
        let host = NSHostingView(rootView: slot(open))
        host.frame = CGRect(x: 0, y: 0, width: 400, height: 500)
        let before = try Drawing(of: host, on: .white).feet(from: 0, to: 100)
        host.rootView = slot(try await question(true))
        let after = try Drawing(of: host, on: .white).feet(from: 0, to: 100)
        // The text has two lines, and below them stand the names.
        #expect(before.count > 2 && after == before)
    }
}
