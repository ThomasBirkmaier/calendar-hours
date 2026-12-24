import HoursScreen
import SwiftUI

/// Draws a text in its room.
struct LabelPainter {
    /// The room below the strip has the same height for every size of the text, so the text has one
    /// size as well.
    private static let size = 13.0
    private static let font = Font.system(size: size).monospacedDigit()

    /// The text and its room.
    let label: HoursScreen.Label

    /// Draws the first form of the text that fits, or nothing when all are too long.
    func paint(_ color: Color, in context: GraphicsContext) {
        guard label.room.width > 0 else { return }
        let room = CGRect(label.room)
        let texts = label.texts.lazy.map { text in
            context.resolve(Text(text).font(Self.font).foregroundStyle(color))
        }
        guard let text = texts.first(where: { width(of: $0) <= room.width }) else { return }
        switch label.side {
        case .leading:
            context.draw(text, at: CGPoint(x: room.minX, y: room.midY), anchor: .leading)
        case .center:
            context.draw(text, at: CGPoint(x: room.midX, y: room.midY), anchor: .center)
        }
    }

    /// Returns how wide a text is on one line.
    private func width(of text: GraphicsContext.ResolvedText) -> Double {
        let endless = CGSize(width: Double.infinity, height: .infinity)
        return text.measure(in: endless).width
    }
}
