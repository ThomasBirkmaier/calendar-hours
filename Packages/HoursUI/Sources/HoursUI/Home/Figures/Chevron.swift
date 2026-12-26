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

    /// How far it has turned from pointing down to pointing up, because the figure is open, from 0
    /// to 1.
    let turn: Double
    /// How far its middle stands above the foot of the text beside it, in points.
    let rise: Double
    @Environment(\.palette)
    private var palette

    private var scale: Double { 1.0.mixed(with: Size.small, turn) }

    var body: some View {
        ChevronShape()
            .stroke(palette.color(of: .soft), style: Self.line)
            .rotationEffect(.degrees(Self.half * turn))
            .frame(width: Size.width * scale, height: Size.height * scale)
            .alignmentGuide(.firstTextBaseline) { $0[VerticalAlignment.center] + rise }
    }
}

extension Chevron {
    /// Creates a sign that stands still.
    init(isOpen: Bool, rise: Double) {
        self.init(turn: isOpen ? 1 : 0, rise: rise)
    }
}
