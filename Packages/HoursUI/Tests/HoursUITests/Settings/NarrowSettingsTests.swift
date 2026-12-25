import CoreGraphics
import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The settings on a narrow screen", .timeLimit(.minutes(1)))
struct NarrowSettingsTests {
    /// The room for the text on the narrowest screen, in points.
    private static let least = 280

    private let test: TestSession

    /// The settings with the longest sentence that a weekly target can have.
    init() async throws {
        test = try TestSession(on: Day(14, in: Month(10, of: 2_026))) { settings in
            try? settings.setTarget(
                .seconds(40.5 * 3_600),
                from: Month(9, of: 2_025),
                at: .distantFuture,
            )
        }
        await test.follow()
    }

    /// Returns how wide the filled frame of the open word is.
    private func frame(of sentence: SettingsSentence, in width: Int) -> Int {
        let view = SentenceView(
            sentence: sentence,
            isResting: false,
            take: { Issue.record("Nobody has asked for \($0).") },
            place: nil,
        )
        let drawing = Drawing(
            of: view.frame(width: Double(width), alignment: .leading),
            on: .white,
            width: width,
            height: 40,
        )
        return (0..<width).prefix { drawing.isPainted(from: $0, to: $0 + 1) }.count
    }

    @Test
    func `a long sentence gets smaller and never cuts its figure`() throws {
        _ = try test.ask(.targets)
        let page = try #require(test.page)
        let sentence = page.sentences[try #require(page.openPlace)]
        let whole = frame(of: sentence, in: 500)
        #expect(whole > 60)
        #expect(Double(frame(of: sentence, in: Self.least)) >= 0.7 * Double(whole))
    }
}
