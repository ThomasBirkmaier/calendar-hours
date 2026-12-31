import CoreGraphics
import HoursScreen
import SwiftUI

@testable import HoursUI

/// Something that was painted, and what can be seen of it.
@MainActor
struct Drawing {
    /// How many pixels lie side by side.
    let width: Int
    /// How many pixels lie one below the other.
    let height: Int

    private let pixels: [UInt8]

    /// The first row below everything that is painted.
    var foot: Int {
        ((0..<height).last { contents(of: $0).contains { $0 < 200 } } ?? -1) + 1
    }

    /// Paints marks, and the glass in front of them, on an area of 100 by 100 points in the colours
    /// for a light background.
    init(_ marks: [Mark], _ runner: Runner? = nil, isGlass: Bool = true) {
        let palette = TonePalette(.light, .standard)
        let canvas = Canvas { context, _ in
            MarkPainter(palette: palette).paint(marks, in: context)
            if let runner {
                RunnerPainter(palette: palette, isGlass: isGlass).paint(runner, in: context)
            }
        }
        self.init(of: canvas, on: .white)
    }

    /// Paints a view on an area of some points, with one pixel for each or with several side by
    /// side.
    init(
        of content: some View,
        on ground: Color,
        width: Int = 100,
        height: Int = 100,
        density: Int = 1,
    ) {
        let view = content.frame(
            width: Double(width),
            height: Double(height),
            alignment: .topLeading,
        )
        let (columns, rows) = (width * density, height * density)
        var bytes = [UInt8](repeating: 255, count: columns * rows)
        let renderer = ImageRenderer(content: view.background(ground))
        renderer.scale = Double(density)
        renderer
            .render { size, paint in
                bytes.withUnsafeMutableBytes { buffer in
                    let context = unsafe CGContext(
                        data: buffer.baseAddress,
                        width: columns,
                        height: rows,
                        bitsPerComponent: 8,
                        bytesPerRow: columns,
                        space: CGColorSpaceCreateDeviceGray(),
                        bitmapInfo: CGImageAlphaInfo.none.rawValue,
                    )
                    guard let context, size.width > 0 else { return }
                    context.scaleBy(x: Double(density), y: Double(density))
                    paint(context)
                }
            }
        pixels = bytes
        self.width = columns
        self.height = rows
    }

    /// Returns how wide a view is when nothing limits it, in points.
    static func width(of content: some View) -> Double { size(of: content.fixedSize()).width }

    /// Returns the size that a view takes, in points.
    static func size(of content: some View) -> CGSize {
        var size = CGSize.zero
        ImageRenderer(content: content).render { taken, _ in size = taken }
        return size
    }

    /// Returns how bright a point is, from 0 for black to 255 for white.
    func brightness(_ left: Int, _ top: Int) -> UInt8 {
        pixels[top * width + left]
    }

    /// Returns whether anything is painted at a point.
    func isPainted(_ left: Int, _ top: Int) -> Bool {
        brightness(left, top) < 200
    }

    /// Returns whether anything is painted in columns of points.
    func isPainted(from left: Int, to right: Int) -> Bool {
        (left..<right)
            .contains { column in
                (0..<height).contains { isPainted(column, $0) }
            }
    }

    /// Returns whether anything is painted in a box.
    func isPainted(in box: CGRect) -> Bool {
        contents(of: box).contains { $0 < 200 }
    }

    /// Returns the feet of the lines of text in some columns, from the top to the bottom.
    func feet(from left: Int, to right: Int) -> [Int] {
        let isDark = (0..<height).map { row in (left..<right).contains { isPainted($0, row) } }
        return isDark.indices.dropFirst().filter { isDark[$0 - 1] && !isDark[$0] }
    }

    /// Returns the row in which most of some columns end at the bottom, which is the foot of the
    /// letters there.
    func commonFoot(from left: Int, to right: Int) -> Int? {
        let ends = (left..<right)
            .compactMap { column in (0..<height).last { isPainted(column, $0) } }
        let counts = Dictionary(grouping: ends) { $0 }.mapValues(\.count)
        return counts.max { ($0.value, $0.key) < ($1.value, $1.key) }?.key
    }

    /// Returns how bright the points of a row are.
    func contents(of row: Int) -> ArraySlice<UInt8> {
        pixels[row * width..<(row + 1) * width]
    }

    /// Returns how bright all points of a box are, row by row.
    func contents(of box: CGRect) -> [UInt8] {
        let columns = max(Int(box.minX), 0)..<min(Int(box.maxX), width)
        let rows = max(Int(box.minY), 0)..<min(Int(box.maxY), height)
        return rows.flatMap { row in columns.map { brightness($0, row) } }
    }
}
