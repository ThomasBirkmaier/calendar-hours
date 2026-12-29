import Foundation
import UIKit
import XCTest

/// Scratch: writes down what a test does and sees, in a folder of the Mac that the script prints.
@MainActor
struct WidgetLookNotes {
    /// What becomes of a picture: the pixels for each point and the quality.
    private enum Picture {
        static let whole = (scale: 1.0, quality: 0.45)
        static let part = (scale: 2.0, quality: 0.75)
        /// Around the widget.
        static let margin = 10.0
        /// A picture wider than any iPhone in points counts pixels, three for each point.
        static let widest = 600.0
        static let pixels = 3.0
    }

    private static let folder = URL(filePath: "/tmp/look-out/", directoryHint: .isDirectory)
    private static let milliseconds = 1_000.0

    /// Whether the widget has been found before, also by an earlier test.
    var hasPlace: Bool {
        FileManager.default.fileExists(atPath: Self.folder.appending(path: "place.txt").path())
    }

    /// Writes down what happens now, with the milliseconds since 1970.
    func say(_ event: String) {
        let time = Int((Date.now.timeIntervalSince1970 * Self.milliseconds).rounded())
        add("\(time) \(event)\n", to: "notes.txt")
    }

    /// Adds a text to a file.
    func add(_ text: String, to name: String) {
        let file = Self.folder.appending(path: name)
        do {
            if !FileManager.default.fileExists(atPath: file.path()) { try Data().write(to: file) }
            let handle = try FileHandle(forWritingTo: file)
            _ = try handle.seekToEnd()
            try handle.write(contentsOf: Data(text.utf8))
            try handle.close()
        } catch {
            XCTFail("\(name) cannot be written: \(error)")
        }
    }

    /// Writes down where the widget lies, for the script that cuts the film.
    func keepPlace(of widget: WidgetLookWidget?) {
        guard let box = widget?.frame else { return }
        add("\(box.minX) \(box.minY) \(box.width) \(box.height)\n", to: "place.txt")
    }

    /// Keeps a picture of the screen, or of a part of it with more detail.
    func keepPicture(_ name: String, of part: CGRect?) {
        let screen = XCUIScreen.main.screenshot().image
        let detail = part == nil ? Picture.whole : Picture.part
        let unit = screen.size.width > Picture.widest ? Picture.pixels : 1
        let size = CGSize(width: screen.size.width / unit, height: screen.size.height / unit)
        let area =
            part?.insetBy(dx: -Picture.margin, dy: -Picture.margin)
            ?? CGRect(origin: .zero, size: size)
        let format = UIGraphicsImageRendererFormat()
        format.scale = detail.scale
        format.opaque = true
        let place = CGRect(origin: CGPoint(x: -area.minX, y: -area.minY), size: size)
        let data = UIGraphicsImageRenderer(size: area.size, format: format)
            .jpegData(withCompressionQuality: detail.quality) { _ in screen.draw(in: place) }
        do {
            try data.write(to: Self.folder.appending(path: "\(name).jpg"))
            say("picture \(name): \(data.count) bytes of a screen of \(screen.size)")
        } catch {
            XCTFail("the picture \(name) cannot be written: \(error)")
        }
    }
}
