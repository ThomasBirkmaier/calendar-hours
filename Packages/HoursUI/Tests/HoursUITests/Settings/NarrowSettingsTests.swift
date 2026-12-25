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
        let view = SentenceView(sentence: sentence, isResting: false) { _ in
            Issue.record("Nobody taps while something is drawn.")
        }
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

    @Test(arguments: [(280, 2), (362, 1)])
    func `a row keeps the shape of the week, whatever its name`(width: Int, lines: Int) {
        let row = ChoiceRow(
            name: "Office of the regional planning commission and its guests",
            account: nil,
            week: [1, 1, 1, 1, 1, 0, 0],
            evidence: "41.6 h a week",
            widest: "used for vacation",
            isChosen: true,
        ) {
            // Nothing stands in front of the name.
            EmptyView()
        }
        let drawing = Drawing(
            of: row.frame(width: Double(width)),
            on: .white,
            width: width,
            height: 44,
        )
        // The strokes of the letters are thinner than the bars.
        let bars = (0..<width - 3)
            .filter { left in
                (0..<34)
                    .contains { top in
                        drawing.contents(of: CGRect(x: left, y: top, width: 3, height: 10))
                            .allSatisfy { $0 < 60 }
                    }
            }
        #expect(!bars.isEmpty)
        // Only in two lines something is painted near the lower edge.
        let foot = CGRect(x: 0, y: 32, width: 60, height: 12)
        #expect(drawing.isPainted(in: foot) == (lines == 2))
    }
}
