import CoreGraphics
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The board that puts views in their places")
struct BoardTests {
    @Test
    func `a view fills its box and nothing around it`() {
        let board = Board {
            Color.black.fills(CGRect(x: 20, y: 30, width: 40, height: 10))
            Color.black
        }
        let drawing = Drawing(of: board, on: .white)
        #expect(drawing.isPainted(20, 30) && drawing.isPainted(59, 39))
        #expect(!drawing.isPainted(19, 35) && !drawing.isPainted(60, 35))
        #expect(!drawing.isPainted(40, 29) && !drawing.isPainted(40, 40))
        // A view without a place is not seen.
        #expect(!drawing.isPainted(0, 0) && !drawing.isPainted(99, 99))
    }

    @Test
    func `the foot of a text stands on its line`() {
        let board = Board {
            Text(verbatim: "H")
                .font(.system(size: 40, weight: .black))
                .stands(TextPlace(foot: 60, left: 10, right: 90, lean: .part(1)))
        }
        let drawing = Drawing(of: board, on: .white)
        let rows = (0..<100).filter { row in (0..<100).contains { drawing.isPainted($0, row) } }
        #expect(rows.last == 59)
        #expect(drawing.isPainted(from: 60, to: 90) && !drawing.isPainted(from: 90, to: 100))
        #expect(!drawing.isPainted(from: 0, to: 50))
    }
}
