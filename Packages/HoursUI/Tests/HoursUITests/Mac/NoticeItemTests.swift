import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The notices in the bar of the window")
struct NoticeItemTests {
    /// What notices look like, and how much room they take.
    private struct Drawn {
        let width: Double
        let height: Double
        let drawing: Drawing
    }

    private static let width = 240

    /// Draws notices, and returns them with the size that they ask for.
    private static func drawing(
        _ notices: [Notice],
        _ scheme: ColorScheme = .light,
        window: Double = 1_120,
    ) -> Drawn {
        let room = Room(size: Size(width: window, height: 860), hasTitleBar: true)
        let item = NoticeItem(rows: NoticeRow.rows(of: notices, in: room)) { tap in
            Issue.record("Nobody has asked for \(tap).")
        }
        var ideal = CGSize.zero
        ImageRenderer(content: item).render { size, _ in ideal = size }
        let ground = scheme == .dark ? Color.black : .white
        let view = item.environment(\.colorScheme, scheme)
        return Drawn(
            width: ideal.width,
            height: ideal.height,
            drawing: Drawing(of: view, on: ground, width: width, height: 60),
        )
    }

    @Test
    func `texts are 17 apart, and 15 when there are three`() {
        #expect(Self.drawing([.notStored]).height == 17)
        #expect(Self.drawing([.notStored, .updateNeeded]).height == 34)
        #expect(Self.drawing([.notStored, .updateNeeded, .holidaysOpen]).height == 15 + 15 + 19)
    }

    @Test
    func `a question that stands alone is as high as a button of the bar`() {
        let alone = Self.drawing([.holidaysOpen])
        #expect(alone.height == 36)
        // The hairline around it is 23 high there, and 19 below another notice.
        let middle = Self.width / 4
        let lines = (0..<60).filter { alone.drawing.brightness(middle, $0) < 250 }
        #expect(((lines.last ?? 0) - (lines.first ?? 0) - 22).magnitude < 1)
        let below = Self.drawing([.updateNeeded, .holidaysOpen])
        #expect(below.height == 17 + 19)
    }

    @Test(arguments: [(Notice.notStored, UInt8(120)), (.holidaysOpen, 200)])
    func `in the dark the words are light, also outside of the content of the window`(
        notice: Notice,
        light: UInt8,
    ) {
        let drawing = Self.drawing([notice], .dark).drawing
        let brightest = (0..<60).flatMap { drawing.contents(of: $0) }.max() ?? 0
        #expect(brightest > light)
    }

    // With all its words, macOS 27 hides the question and the button in a menu there.
    @Test(arguments: [Notice.notStored, .updateNeeded, .holidaysOpen])
    func `in a narrow window a notice is short`(notice: Notice) {
        #expect(Self.drawing([notice], window: 400).width < 90)
        #expect(Self.drawing([notice], window: 500).width > 100)
    }

    @Test
    func `nothing to say takes no room`() {
        #expect(Self.drawing([]).height == 0)
        #expect(!Self.drawing([]).drawing.isPainted(from: 0, to: Self.width))
    }
}
