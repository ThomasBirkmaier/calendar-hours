import HoursScreen
import SwiftUI

/// The “i” on the button that tells how the app counts.
struct InfoSign: View {
    private typealias Design = GlassDesign.Info

    @Environment(\.palette)
    private var palette

    var body: some View {
        Canvas { context, size in
            let ink = GraphicsContext.Shading.color(palette.color(of: .ink))
            let area = CGRect(origin: .zero, size: size)
            let stem = Path { path in
                path.move(to: CGPoint(x: area.midX, y: area.midY - Design.head))
                path.addLine(to: CGPoint(x: area.midX, y: area.midY + Design.foot))
            }
            let line = StrokeStyle(lineWidth: GlassDesign.line, lineCap: .round)
            context.stroke(stem, with: ink, style: line)
            let dot = CGRect(x: area.midX, y: area.midY - Design.dot, width: 0, height: 0)
                .insetBy(dx: -Design.radius, dy: -Design.radius)
            context.fill(Path(ellipseIn: dot), with: ink)
        }
    }
}
