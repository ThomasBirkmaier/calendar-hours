#if os(macOS)
    import AppKit
    import HoursScreen
    import SwiftUI

    /// Hands on what two fingers on the trackpad do.
    struct PinchGesture: NSGestureRecognizerRepresentable {
        /// Takes a part of the movement.
        let report: (Pinch) -> Void

        func makeNSGestureRecognizer(context _: Context) -> NSMagnificationGestureRecognizer {
            NSMagnificationGestureRecognizer()
        }

        func handleNSGestureRecognizerAction(
            _ recognizer: NSMagnificationGestureRecognizer,
            context _: Context,
        ) {
            guard let stage = Stage(recognizer.state) else { return }
            Pinch.read(stage, factor: 1 + recognizer.magnification).forEach(report)
        }
    }
#endif
