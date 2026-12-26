import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The notices in the bar of the window")
struct NoticeItemTests {
    private static let width = 240

    /// Draws notices, and returns how high they are and the rows in which their letters begin.
    private static func drawing(
        _ notices: [Notice],
        _ scheme: ColorScheme = .light,
    ) -> (height: Double, drawing: Drawing) {
        let room = Room(size: Size(width: 440, height: 860), hasTitleBar: true)
        let item = NoticeItem(rows: NoticeRow.rows(of: notices, in: room)) { tap in
            Issue.record("Nobody has asked for \(tap).")
        }
        var ideal = CGSize.zero
        ImageRenderer(content: item).render { size, _ in ideal = size }
        let ground = scheme == .dark ? Color.black : .white
        let view = item.environment(\.colorScheme, scheme)
        return (ideal.height, Drawing(of: view, on: ground, width: width, height: 60))
    }

    @Test
    func `texts are 17 apart, and 15 when there are three`() {
        #expect(Self.drawing([.notStored]).height == 17)
        #expect(Self.drawing([.notStored, .updateNeeded]).height == 34)
        #expect(Self.drawing([.notStored, .updateNeeded, .holidaysOpen]).height == 15 + 15 + 19)
    }

    @Test
    func `a question that stands alone is as high as a button of the bar`() {
        let (height, drawing) = Self.drawing([.holidaysOpen])
        #expect(height == 36)
        // The hairline around it is 23 high there, and 19 below another notice.
        let middle = Self.width / 4
        let lines = (0..<60).filter { drawing.brightness(middle, $0) < 250 }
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

    @Test
    func `nothing to say takes no room`() {
        #expect(Self.drawing([]).height == 0)
        #expect(!Self.drawing([]).drawing.isPainted(from: 0, to: Self.width))
    }
}
