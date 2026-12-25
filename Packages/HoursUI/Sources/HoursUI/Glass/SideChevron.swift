import HoursScreen
import SwiftUI

/// A chevron that points to an earlier or to a later time.
struct SideChevron: View {
    private static let quarter = 90.0

    /// Whether it points to the right, into the future.
    let isForward: Bool
    /// The height from one end to the other, which is twice the width.
    let height: Double
    /// How thick its line is.
    var line = GlassDesign.line
    @Environment(\.palette)
    private var palette

    var body: some View {
        ChevronShape()
            .stroke(
                palette.color(of: .ink),
                style: StrokeStyle(
                    lineWidth: line,
                    lineCap: .round,
                    lineJoin: .round,
                ),
            )
            .frame(width: height, height: height.half)
            .rotationEffect(.degrees(isForward ? -Self.quarter : Self.quarter))
            .frame(width: height.half, height: height)
    }
}
