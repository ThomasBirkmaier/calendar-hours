#if os(macOS)
    import AppKit
    import HoursScreen
    import SwiftUI

    /// Hands on the clicks on the strip.
    ///
    /// Its twin on an iPhone, the `TouchGesture`, tells of a finger as soon as it lies there. A
    /// button of the mouse means something only once it is up again or has gone a little way.
    struct ClickGesture: NSGestureRecognizerRepresentable {
        /// Takes the place of a click, from the upper left corner of the strip, and its time, in
        /// seconds since the start of the device.
        let report: (Spot, TimeInterval) -> Void

        func makeNSGestureRecognizer(context _: Context) -> NSClickGestureRecognizer {
            NSClickGestureRecognizer()
        }

        func handleNSGestureRecognizerAction(
            _ recognizer: NSClickGestureRecognizer,
            context: Context,
        ) {
            guard recognizer.state == .ended else { return }
            let time = NSApplication.shared.currentEvent?.timestamp
            report(
                Spot(context.converter.localLocation),
                time ?? ProcessInfo.processInfo.systemUptime,
            )
        }
    }
#endif
