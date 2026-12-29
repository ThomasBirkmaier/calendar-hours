import AppKit
import CoreGraphics
import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("What a pointer needs smaller than a finger")
struct SettingsSizesTests {
    private let test: TestSession

    init() async throws {
        test = try TestSession { $0.countDaysOnSite(true) }
        await test.follow()
    }

    /// Returns how high a question is with the sizes for a pointer or for a finger.
    private func height(_ question: QuestionPage, _ sizes: SettingsSizes) -> Double {
        let view = QuestionView(
            question: question,
            explanation: nil,
            formats: test.session.formats,
        ) { tap in
            Issue.record("Nobody has asked for \(tap).")
        }
        .environment(\.settingsSizes, sizes)
        .environment(\.signScale, sizes.signs)
        .frame(width: 388)
        return NSHostingView(rootView: view).fittingSize.height
    }

    @Test(arguments: [
        (Place.Question.calendars(.work), 34.0, 44.0), (.titles(.holidays), 40, 48),
        (.targets, 38, 48), (.goal, 38, 48),
    ])
    func `each row of a question is lower, and as high as its geometry says`(
        question: Place.Question,
        pointer: Double,
        touch: Double,
    ) throws {
        let page = try test.ask(question)
        for (sizes, row) in [(SettingsSizes.pointer, pointer), (.touch, touch)] {
            let rows = QuestionRows(page, explanation: nil, scale: 1, sizes)
            #expect(rows.height == row)
            #expect(abs(height(page, sizes) - (4 + Double(rows.count) * row + 14)) < 5)
        }
    }

    @Test
    func `the signs of a window have the size of its letters`() {
        let sizes = SettingsSizes.pointer
        #expect(sizes.letters == 15.0 / 17 && SettingsSizes.touch.letters == 1)
        #expect(
            sizes.sign(of: 18, sizes.signs) == 18 && sizes.sign(of: 18, sizes.signs * 2) == 36
        )
        #expect(sizes.box(38, 0.5) == 34 && sizes.box(38, 2) == 76)
    }
}
