import CoreGraphics
import SwiftUI

/// Gives the lines of a text a height, half of whose air lies above and half below a line.
struct LineHeight: ViewModifier {
    /// The size of the text, in points.
    let size: Double
    /// The height of a line as a part of the size.
    let line: Double

    private var air: Double { size * line - SystemFont.height(ofLine: size) }

    func body(content: Content) -> some View {
        content
            .lineSpacing(max(air, 0))
            .padding(.vertical, air.half)
            .fixedSize(horizontal: false, vertical: true)
    }
}
