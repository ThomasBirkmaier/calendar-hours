import CoreGraphics
import HoursScreen
import SwiftUI

/// The sign at the end of the line of the other calendars.
///
/// It is a chevron that opens their list and turns into a cross that closes all of them. It always
/// stands at the same place.
struct OthersSign: View {
    /// What the line keeps free for it at its end, in front of what each line keeps free.
    static let room = 20.0
    /// From its middle to the end of the line, and half of its box.
    private static let inset = 5.0
    private static let half = 7.0
    private static let line = StrokeStyle(
        lineWidth: Chevron.Size.line,
        lineCap: .round,
        lineJoin: .round,
    )

    /// Whether the list or the titles of a calendar are open, so that it closes them.
    let isOpen: Bool
    /// Where everything stands.
    let measures: HomeMeasures
    @Environment(\.palette)
    private var palette

    var body: some View {
        CrossShape(turn: isOpen ? 1 : 0)
            .stroke(palette.color(of: isOpen ? .ink : .soft), style: Self.line)
            .animation(.calm(Springs.sign), value: isOpen)
            // Only its lines turn little by little. Its place is that of the moment.
            .geometryGroup()
            .allowsHitTesting(false)
            .fills(box)
    }

    private var box: CGRect {
        let middle = CGPoint(
            x: measures.columns.right - Self.inset,
            y: measures.heights.calendars - OnMiddle.foot * measures.text,
        )
        return CGRect(origin: middle, size: .zero).insetBy(dx: -Self.half, dy: -Self.half)
    }
}
