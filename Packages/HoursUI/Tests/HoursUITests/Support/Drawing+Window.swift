import AppKit
import SwiftUI
import Testing

@testable import HoursUI

extension Drawing {
    /// Paints a view as a window does, also what scrolls, which the other way leaves out.
    ///
    /// - Parameters:
    ///   - content: The view.
    ///   - ground: The colour behind it.
    ///   - size: How large it is, in points and in pixels.
    /// - Throws: An error when the system gives no picture.
    init(inWindow content: some View, on ground: Color, _ size: CGSize) throws {
        let host = NSHostingView(
            rootView: content.frame(width: size.width, height: size.height).background(ground)
        )
        host.frame = CGRect(origin: .zero, size: size)
        host.layoutSubtreeIfNeeded()
        let map = try #require(host.bitmapImageRepForCachingDisplay(in: host.bounds))
        host.cacheDisplay(in: host.bounds, to: map)
        let image = try #require(map.cgImage)
        self.init(
            of: Image(decorative: image, scale: 1).resizable(),
            on: ground,
            width: Int(size.width),
            height: Int(size.height),
        )
    }
}
