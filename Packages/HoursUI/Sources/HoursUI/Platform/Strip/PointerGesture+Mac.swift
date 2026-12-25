#if os(macOS)
    import AppKit
    import SwiftUI

    /// Hands on the way of a pressed pointer on the strip.
    struct PointerGesture: NSGestureRecognizerRepresentable {
        /// Takes a part of the way.
        let report: (PointerDrag) -> Void

        func makeNSGestureRecognizer(context _: Context) -> PointerRecognizer {
            PointerRecognizer()
        }

        func handleNSGestureRecognizerAction(_ recognizer: PointerRecognizer, context _: Context) {
            recognizer.takePart().map(report)
        }
    }
#endif
