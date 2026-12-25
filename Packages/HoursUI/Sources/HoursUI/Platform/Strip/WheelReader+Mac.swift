#if os(macOS)
    import SwiftUI

    /// Hands on the wheel and the trackpad in the window of the strip.
    struct WheelReader: NSViewRepresentable {
        /// Takes a part of a swipe or a turn that means the strip.
        let report: (Swipe) -> Void

        func makeNSView(context _: Context) -> WheelView { WheelView(report: report) }

        func updateNSView(_: WheelView, context _: Context) {
            // The one who takes the swipes stays the same.
        }
    }
#endif
