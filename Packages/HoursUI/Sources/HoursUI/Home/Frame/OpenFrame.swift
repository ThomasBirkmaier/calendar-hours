import HoursCore
import HoursScreen
import SwiftUI

/// The frame around the figure that is open.
///
/// It goes from one figure to the next, and each frame of the movement finds it around the box that
/// the figure has at this moment.
struct OpenFrame: View {
    /// The frame of the open week comes with the finger, on this part of the way.
    private static let comes = 0.3...0.9

    /// The figure that is open, or the last one.
    let trail: FrameTrail
    /// Where everything stands.
    let measures: HomeMeasures
    @Environment(\.palette)
    private var palette

    /// The figure around which the frame is.
    ///
    /// A finger that pulls the week open has no step yet.
    private var figure: Step? {
        !trail.isOpen && measures.opening > 0 ? .tap(.hours(.week)) : trail.figure
    }
    private var strength: Double {
        if figure == .tap(.hours(.week)), !trail.travels {
            return measures.opening.part(of: Self.comes)
        }
        return trail.isOpen ? 1 : 0
    }

    var body: some View {
        if let figure, let box = measures.frame(of: figure) {
            FrameShape(box: box, grid: measures.grid)
                .stroke(palette.color(of: .edge), lineWidth: measures.grid.width(LineWidth.hair))
                .animation(trail.travels ? .calm(Springs.travel) : nil, value: figure)
                .opacity(strength)
                .animation(.calm(Springs.frame), value: trail.isOpen)
                .fills(CGRect(x: 0, y: 0, width: measures.width, height: measures.heights.strip))
        }
    }
}
