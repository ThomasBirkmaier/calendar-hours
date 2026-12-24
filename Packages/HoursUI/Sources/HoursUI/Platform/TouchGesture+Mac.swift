#if os(macOS)
    import AppKit
    import HoursScreen
    import SwiftUI

    /// Hands on the clicks on the strip.
    ///
    /// A pointer does not hold the strip, and a trackpad reports no touch of its own.
    struct TouchGesture: NSGestureRecognizerRepresentable {
        /// Takes a touch.
        let report: (Touch) -> Void

        func makeNSGestureRecognizer(context _: Context) -> NSClickGestureRecognizer {
            NSClickGestureRecognizer()
        }

        func handleNSGestureRecognizerAction(
            _ recognizer: NSClickGestureRecognizer,
            context: Context,
        ) {
            guard recognizer.state == .ended else { return }
            report(.leaves(tap: Spot(context.converter.localLocation)))
        }
    }
#endif
