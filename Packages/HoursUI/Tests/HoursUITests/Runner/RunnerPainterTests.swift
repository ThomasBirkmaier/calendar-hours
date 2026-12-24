import SwiftUI
import Testing

@testable import HoursScreen
@testable import HoursUI

@MainActor
@Suite("Weeks above the glass")
struct RunnerPainterTests {
    /// A day whose left edge lies in the rim of the runner.
    private static let day = Mark(
        .block(Box(left: 30, top: 30, width: 20, height: 40), radius: 0, isFilled: true),
        .site,
    )

    private func draw(_ marks: [Mark], isBent: Bool) -> Drawing {
        Drawing { context in
            RunnerPainter(runner: .wide, palette: TonePalette(.light), isBent: isBent)
                .paint(marks, in: context)
        }
    }

    @Test
    func `glass draws a day out to its edge and leaves the rest as it is`() {
        let plain = draw([Self.day], isBent: false)
        let bent = draw([Self.day], isBent: true)
        #expect(!plain.isPainted(25, 50) && bent.isPainted(25, 50))
        #expect(plain.isPainted(45, 50) && bent.isPainted(45, 50))
        #expect(!plain.isPainted(52, 50) && !bent.isPainted(52, 50))
    }

    @Test
    func `nothing is drawn beside the runner`() {
        let wide = Mark(
            .block(Box(left: 0, top: 0, width: 100, height: 100), radius: 0, isFilled: true),
            .site,
        )
        for isBent in [true, false] {
            let drawing = draw([wide], isBent: isBent)
            #expect(drawing.isPainted(50, 50) && drawing.isPainted(22, 50))
            #expect(!drawing.isPainted(from: 0, to: 19) && !drawing.isPainted(from: 81, to: 100))
            #expect(!drawing.isPainted(50, 8) && !drawing.isPainted(50, 92))
        }
    }

    @Test
    func `a text ends before the rim in which it could not be read`() {
        let room = Box(left: 0, top: 40, width: 100, height: 19)
        let text = HoursScreen.Label(texts: ["mmmmmmmmm"], room: room, .center)
        let drawing = draw([Mark(.label(text), .ink)], isBent: true)
        #expect(drawing.isPainted(from: 34, to: 66))
        #expect(!drawing.isPainted(from: 0, to: 32) && !drawing.isPainted(from: 68, to: 100))
    }
}
