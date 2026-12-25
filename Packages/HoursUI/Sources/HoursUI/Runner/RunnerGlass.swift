import HoursScreen
import SwiftUI

/// The glass of the system in the form of the runner.
///
/// It grows by itself under a finger. The touch goes on to the strip.
struct RunnerGlass: View {
    /// How much of the content is seen, which is nothing for an eye.
    ///
    /// Without any content, the glass does not answer a finger.
    private static let trace = 0.001

    /// Where the glass lies while no finger holds the strip.
    let box: Box
    /// How round its corners are.
    let radius: Double

    var body: some View {
        Color.white.opacity(Self.trace)
            .frame(width: box.width, height: box.height)
            .glassEffect(
                .clear.interactive(),
                in: .rect(cornerRadius: radius, style: .circular),
            )
            .offset(x: box.left, y: box.top)
            .allowsHitTesting(false)
    }
}
