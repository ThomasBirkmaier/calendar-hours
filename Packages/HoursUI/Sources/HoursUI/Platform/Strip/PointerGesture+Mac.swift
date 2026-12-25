#if os(macOS)
    import AppKit
    import HoursScreen
    import SwiftUI

    /// Hands on the way of a pressed pointer on the strip.
    struct PointerGesture: NSGestureRecognizerRepresentable {
        /// Takes a part of the way.
        let report: (PointerDrag) -> Void

        func makeNSGestureRecognizer(context _: Context) -> PointerRecognizer {
            PointerRecognizer()
        }

        func handleNSGestureRecognizerAction(_ recognizer: PointerRecognizer, context: Context) {
            recognizer.takePart(at: Spot(context.converter.localLocation)).map(report)
        }
    }
#endif
