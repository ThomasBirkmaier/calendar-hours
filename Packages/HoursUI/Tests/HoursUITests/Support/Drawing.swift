import CoreGraphics
import HoursScreen
import SwiftUI

@testable import HoursUI

/// Something that was painted, and what can be seen of it.
@MainActor
struct Drawing {
    private static let side = 100

    private let pixels: [UInt8]

    /// The first column of points, from the left, in which anything is painted, or nil.
    var firstPainted: Int? { (0..<Self.side).first { isPainted(from: $0, to: $0 + 1) } }

    /// Paints marks on an area of 100 by 100 points in the colours for a light background.
    init(_ marks: [Mark]) {
        self.init { context in
            MarkPainter(palette: TonePalette(.light), bend: nil).paint(marks, in: context)
        }
    }

    /// Paints on an area of 100 by 100 points.
    init(_ draw: @escaping (GraphicsContext) -> Void) {
        self.init(of: Canvas { context, _ in draw(context) }, on: .white)
    }

    /// Paints a view on an area of 100 by 100 points.
    init(of content: some View, on ground: Color) {
        let edge = Double(Self.side)
        let view = content.frame(width: edge, height: edge, alignment: .topLeading)
        var bytes = [UInt8](repeating: 255, count: Self.side * Self.side)
        ImageRenderer(content: view.background(ground))
            .render { size, paint in
                bytes.withUnsafeMutableBytes { buffer in
                    let context = unsafe CGContext(
                        data: buffer.baseAddress,
                        width: Self.side,
                        height: Self.side,
                        bitsPerComponent: 8,
                        bytesPerRow: Self.side,
                        space: CGColorSpaceCreateDeviceGray(),
                        bitmapInfo: CGImageAlphaInfo.none.rawValue,
                    )
                    guard let context, size.width > 0 else { return }
                    paint(context)
                }
            }
        pixels = bytes
    }

    /// Returns how bright a point is, from 0 for black to 255 for white.
    func brightness(_ left: Int, _ top: Int) -> UInt8 {
        pixels[top * Self.side + left]
    }

    /// Returns whether anything is painted at a point.
    func isPainted(_ left: Int, _ top: Int) -> Bool {
        brightness(left, top) < 200
    }

    /// Returns whether anything is painted in columns of points.
    func isPainted(from left: Int, to right: Int) -> Bool {
        (left..<right)
            .contains { column in
                (0..<Self.side).contains { isPainted(column, $0) }
            }
    }
}
