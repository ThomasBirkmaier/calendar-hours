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
                report(.lands(delay: delay, spot: spot(of: recognizer, context)))
            case .ends:
                report(.leaves(tap: spot(of: recognizer, context)))
            case .isLost: report(.leaves(tap: nil))
            case .goesOn, nil: break
            }
        }

        /// Returns where the only finger came down, unless it has done something else since.
        private func spot(of recognizer: TouchRecognizer, _ context: Context) -> Spot? {
            recognizer.tap.map { Spot(context.converter.convert(globalPoint: $0)) }
        }
    }
#endif
