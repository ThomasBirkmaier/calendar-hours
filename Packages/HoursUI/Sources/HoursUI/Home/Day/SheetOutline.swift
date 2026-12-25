import SwiftUI

/// The outline of the sheet of a day, which moves and grows with it.
///
/// Its texts are only seen inside of it, also while the sheet goes from one day to another.
struct SheetOutline: Shape {
    /// The sheet inside the view.
    var box: CGRect

    var animatableData: CGRect.AnimatableData {
        get { box.animatableData }
        set { box.animatableData = newValue }
    }

    func path(in _: CGRect) -> Path {
        Path(roundedRect: box, cornerRadius: SheetDesign.corner, style: .circular)
    }
}
