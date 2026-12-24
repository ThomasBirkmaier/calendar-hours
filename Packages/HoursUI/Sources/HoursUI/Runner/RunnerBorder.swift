import HoursScreen
import SwiftUI

/// The border that says where the runner lies when it has no glass.
///
/// It lies above the weeks, which would hide it where they go on beside the runner.
struct RunnerBorder: View {
    private static let width = 1.0

    /// Where the runner lies.
    let runner: Runner
    @Environment(\.colorScheme)
    private var scheme

    var body: some View {
        RoundedRectangle(cornerRadius: runner.radius)
            .strokeBorder(TonePalette(scheme).color(of: .soft), lineWidth: Self.width)
            .frame(width: runner.box.width, height: runner.box.height)
            .offset(x: runner.box.minX, y: runner.box.minY)
    }
}
