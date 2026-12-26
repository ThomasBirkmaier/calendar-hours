#if os(macOS)
    import AppKit
    import HoursScreen
    import SwiftUI

    /// Hands on the way of a pressed pointer on the strip.
    struct PointerGesture: NSGestureRecognizerRepresentable {
        /// Takes whether the button is down.
        let press: (Bool) -> Void
        /// Takes a part of the way.
        let report: (PointerDrag) -> Void

        func makeNSGestureRecognizer(context _: Context) -> PointerRecognizer {
            let recognizer = PointerRecognizer()
            recognizer.press = press
            return recognizer
        }

        func handleNSGestureRecognizerAction(_ recognizer: PointerRecognizer, context: Context) {
            recognizer.takePart(at: Spot(context.converter.localLocation)).map(report)
        }
    }
#endif
