import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("How the panel of the rules comes and goes")
struct PanelTransitionTests {
    @Test
    func `the texts are seen only between coming and going, twelve points from the edges`() {
        func drawing(_ phase: TransitionPhase) -> Drawing {
            let panel = PanelTransition()
                .apply(content: Color.black.frame(height: 40), phase: phase)
            return Drawing(of: panel, on: .white)
        }
        for phase in [TransitionPhase.willAppear, .didDisappear] {
            #expect(!drawing(phase).isPainted(from: 0, to: 100))
        }
        let whole = drawing(.identity)
        #expect(whole.isPainted(13, 20) && whole.isPainted(86, 20))
        #expect(!whole.isPainted(11, 20) && !whole.isPainted(88, 20))
    }

    @Test
    func `its glass grows out of the button below it`() {
        let panel = CGSize(width: 372, height: 300)
        #expect(PanelGlass.box(isWhole: true, in: panel) == CGRect(origin: .zero, size: panel))
        // The button stands 16 from the edge of the screen, and the panel 12.
        let button = PanelGlass.box(isWhole: false, in: panel)
        #expect(button == CGRect(x: 4, y: 310, width: 48, height: 48))
    }
}
