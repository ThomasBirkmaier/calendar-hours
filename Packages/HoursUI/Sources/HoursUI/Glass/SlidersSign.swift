import HoursScreen
import SwiftUI

/// Two level lines with a ring on each, on the button of the calendars and rules.
struct SlidersSign: View {
    private typealias Design = GlassDesign.Sliders

    /// The rings: right above and left below.
    private static let rings = [
        CGPoint(x: Design.rightRing, y: Design.upper),
        CGPoint(x: Design.leftRing, y: Design.lower),
    ]

    @Environment(\.palette)
    private var palette

    var body: some View {
        Path { path in
            for ring in Self.rings {
                path.move(to: CGPoint(x: Design.start, y: ring.y))
                path.addLine(to: CGPoint(x: ring.x - Design.radius, y: ring.y))
                path.move(to: CGPoint(x: ring.x + Design.radius, y: ring.y))
                path.addLine(to: CGPoint(x: Design.end, y: ring.y))
                path.addEllipse(
                    in: CGRect(origin: ring, size: .zero)
                        .insetBy(dx: -Design.radius, dy: -Design.radius)
                )
            }
        }
        .stroke(
            palette.color(of: .ink),
            style: StrokeStyle(lineWidth: Design.line, lineCap: .round),
        )
        .frame(width: Design.side, height: Design.side)
    }
}
