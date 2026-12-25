import SwiftUI

/// Lets the sheet of a day come out of the row of the day and go back into it.
///
/// What goes is not drawn anew any more, although the row below it can have changed or left. So the
/// sheet dissolves on the last part of its way.
struct SheetTransition: Transition {
    /// Where the row lies.
    let row: CGRect
    /// Where the sheet lies.
    let sheet: CGRect

    private var fade: Animation {
        let way = Springs.sheet
        return .linear(duration: way * (1 - SheetDesign.goes)).delay(way * SheetDesign.goes)
    }

    func body(content: Content, phase: TransitionPhase) -> some View {
        let box = phase.isIdentity ? sheet : row
        content
            .background {
                Board { SheetGround().fills(box) }
            }
            .clipShape(SheetOutline(box: box))
            .animation(fade) { $0.opacity(phase == .didDisappear ? 0 : 1) }
            .allowsHitTesting(phase.isIdentity)
    }
}
