import HoursScreen
import SwiftUI

/// The sign beside a figure that something opens or closes.
struct Chevron: View {
    /// The numbers of the sign, in points.
    enum Size {
        /// The one that points down.
        static let width = 10.0
        static let height = 5.0
        /// The one that points up, as a part of the other one.
        static let small = 0.92
        /// Half of its width.
        static let half = (width * small).half
        static let line = 1.5
    }

    private static let line = StrokeStyle(
        lineWidth: Size.line,
        lineCap: .round,
        lineJoin: .round,
    )
    private static let half = 180.0

    /// Whether it points up, because the figure is open.
    let isOpen: Bool
    /// How far its middle stands above the foot of the text beside it, in points.
    let rise: Double
    @Environment(\.palette)
    private var palette

    private var scale: Double { isOpen ? Size.small : 1 }

    var body: some View {
        ChevronShape()
            .stroke(palette.color(of: .soft), style: Self.line)
            .rotationEffect(.degrees(isOpen ? Self.half : 0))
            .frame(width: Size.width * scale, height: Size.height * scale)
            .alignmentGuide(.firstTextBaseline) { $0[VerticalAlignment.center] + rise }
    }
}
