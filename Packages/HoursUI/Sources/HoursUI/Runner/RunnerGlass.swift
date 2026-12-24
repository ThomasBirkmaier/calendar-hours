import SwiftUI

/// The glass of the system in the shape of the runner.
struct RunnerGlass: View {
    /// How much of the content is seen, which is nothing for an eye.
    ///
    /// Without any content, the glass does not react to a finger.
    private static let trace = 0.001

    /// Where the runner lies.
    let runner: Runner

    var body: some View {
        Color.white.opacity(Self.trace)
            .frame(width: runner.box.width, height: runner.box.height)
            .glassEffect(.clear.interactive(), in: .rect(cornerRadius: runner.radius))
            .offset(x: runner.box.minX, y: runner.box.minY)
    }
}
