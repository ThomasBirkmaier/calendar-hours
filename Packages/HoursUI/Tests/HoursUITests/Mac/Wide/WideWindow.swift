import CoreGraphics
import HoursScreen

@testable import HoursUI

/// The two arrangements of a wide window, each with the size of a common one.
enum WideWindow: CaseIterable {
    /// October and 2026 stand side by side below the days.
    case page
    /// They stand on a leaf of their own beside the days.
    case sheet

    /// The room of the window below its title bar, with the whole window in it.
    var box: CGRect {
        switch self {
        case .page: CGRect(x: 0, y: 0, width: 860, height: 600)
        case .sheet: CGRect(x: 0, y: 0, width: 1_120, height: 720)
        }
    }

    /// The same with the title bar above it, into which the frame of a figure can reach.
    var whole: CGRect {
        CGRect(x: 0, y: box.minY - 52, width: box.width, height: box.height + 52)
    }

    /// Lets the picture of a session have the size of this window.
    @MainActor
    func open(_ test: TestSession) {
        let size = Size(width: box.width, height: box.height)
        test.session.adapt(to: Room(size: size, hasTitleBar: true), reducesMotion: false)
        test.rest()
    }
}
