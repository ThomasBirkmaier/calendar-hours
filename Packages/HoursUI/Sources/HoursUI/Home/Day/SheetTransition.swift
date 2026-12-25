import SwiftUI

/// Lets the sheet of a day come out of the row of the day and go back into it.
struct SheetTransition: Transition {
    /// Where the row lies.
    let row: CGRect
    /// Where the sheet lies.
    let sheet: CGRect

    func body(content: Content, phase: TransitionPhase) -> some View {
        let box = phase.isIdentity ? sheet : row
        content
            .background {
                Board { SheetGround().fills(box) }
            }
            .clipShape(SheetOutline(box: box))
            .allowsHitTesting(phase.isIdentity)
    }
}
