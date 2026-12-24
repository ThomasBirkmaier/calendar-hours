#if os(iOS)
    import HoursScreen
    import SwiftUI

    /// Hands on the touches of the fingers on the strip.
    struct TouchGesture: UIGestureRecognizerRepresentable {
        /// Takes a touch.
        let report: (Touch) -> Void

        func makeUIGestureRecognizer(context _: Context) -> TouchRecognizer {
            TouchRecognizer()
        }

        func handleUIGestureRecognizerAction(_ recognizer: TouchRecognizer, context: Context) {
            switch Stage(recognizer.state) {
            case .begins:
                let delay = ProcessInfo.processInfo.systemUptime - recognizer.start
                report(.lands(delay: delay))
            case .ends:
                let tap = recognizer.tap.map { context.converter.convert(globalPoint: $0) }
                report(.leaves(tap: tap.map(Spot.init)))
            case .isLost: report(.leaves(tap: nil))
            case .goesOn, nil: break
            }
        }
    }
#endif
