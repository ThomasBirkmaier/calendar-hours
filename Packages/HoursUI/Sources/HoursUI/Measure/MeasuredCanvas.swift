import SwiftUI

/// A canvas that reports to a meter how long its drawing takes.
struct MeasuredCanvas: View {
    /// What measures, or nil.
    let meter: StripMeter?
    /// Draws the picture.
    let paint: (GraphicsContext) -> Void

    var body: some View {
        Canvas { context, _ in
            if let meter {
                meter.measure { paint(context) }
            } else {
                paint(context)
            }
        }
    }
}
