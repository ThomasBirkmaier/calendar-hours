import AppKit
import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The text above the titles", .timeLimit(.minutes(1)))
struct KeptExplanationTests {
    private let test: TestSession

    init() async throws {
        test = try TestSession(on: Day(14, in: Month(10, of: 2_026))) { $0.countDaysOnSite(false) }
        await test.follow()
    }

    /// Selects the title of the commute or clears it, and returns the question then.
    private func question(_ isSelected: Bool) async throws -> QuestionPage {
        try await test.countDaysOnSite(isSelected)
        return try #require(test.page?.question)
    }

    @Test
    func `it stays until the question closes, whatever is ticked`() async throws {
        let open = try test.ask(.titles(.commute))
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
        _ = try test.ask(.titles(.commute))
        let ticked = try await question(true)
        var kept = KeptExplanation()
        kept.keep(ticked)
        let cleared = try await question(false)
        #expect(cleared.explanation != nil && kept.text(of: cleared) == nil)
        #expect(KeptExplanation().text(of: cleared) == cleared.explanation)
    }

    @Test
    func `as long as there is no title it is not yet decided`() throws {
        var kept = KeptExplanation()
        kept.keep(nil)
        kept.keep(try test.ask(.calendars(.work)))
        #expect(kept == KeptExplanation())
        kept.keep(try test.ask(.titles(.commute)))
        #expect(kept != KeptExplanation())
    }

    @Test
    func `no title moves with a tick`() async throws {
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
        func feet(in host: NSHostingView<some View>) throws -> [Int] {
            host.layoutSubtreeIfNeeded()
            let map = try #require(host.bitmapImageRepForCachingDisplay(in: host.bounds))
            host.cacheDisplay(in: host.bounds, to: map)
            let image = try #require(map.cgImage)
            let view = Image(decorative: image, scale: 1).resizable()
            return Drawing(of: view, on: .white, width: 400, height: 500).feet(from: 0, to: 100)
        }
        let open = try test.ask(.titles(.commute))
        let host = NSHostingView(rootView: slot(open))
        host.frame = CGRect(x: 0, y: 0, width: 400, height: 500)
        let before = try feet(in: host)
        host.rootView = slot(try await question(true))
        let after = try feet(in: host)
        // The text has two lines. Below them only the mark of the ticked title goes, and its name
        // takes the usual place in the row.
        #expect(before.count == 6 && after.count == 5)
        #expect(after.prefix(2) == before.prefix(2) && after.suffix(2) == before.suffix(2))
    }
}
