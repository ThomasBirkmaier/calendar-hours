import AppKit
import SwiftUI

@testable import HoursUI

/// A window that nobody sees, in which a view lives on and moves as on the screen.
@MainActor
final class HiddenWindow<Shown: View> {
    private let host: NSHostingView<Shown>
    private let window = NSWindow()

    /// Creates the window with the first state of a view.
    init(_ view: Shown, size: CGSize) {
        host = NSHostingView(rootView: view)
        host.frame = CGRect(origin: .zero, size: size)
        window.isReleasedWhenClosed = false
        window.contentView?.addSubview(host)
        host.layoutSubtreeIfNeeded()
    }

    /// Lets the view go to its next state.
    func show(_ view: Shown) {
        host.rootView = view
    }

    /// Returns what is seen now on white.
    func drawing() throws -> Drawing {
        try Drawing(of: host, on: .white)
    }

    deinit {
        // The window goes with it.
    }
}
