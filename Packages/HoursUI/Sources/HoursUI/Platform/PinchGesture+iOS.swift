#if os(iOS)
    import HoursScreen
    import SwiftUI

    /// Hands on what two fingers do, while the strip can go on scrolling under them.
    struct PinchGesture: UIGestureRecognizerRepresentable {
        /// Lets every other recogniser go on.
        final class Neighbour: NSObject, UIGestureRecognizerDelegate {
            func gestureRecognizer(
                _: UIGestureRecognizer,
                shouldRecognizeSimultaneouslyWith _: UIGestureRecognizer,
            ) -> Bool {
                true
            }

            deinit {
                // Nothing has to be given back.
            }
        }

        /// Takes a part of the movement.
        let report: (Pinch) -> Void

        func makeCoordinator(converter _: CoordinateSpaceConverter) -> Neighbour {
            Neighbour()
        }

        func makeUIGestureRecognizer(context: Context) -> UIPinchGestureRecognizer {
            let recognizer = UIPinchGestureRecognizer()
            recognizer.delegate = context.coordinator
            return recognizer
        }

        func handleUIGestureRecognizerAction(
            _ recognizer: UIPinchGestureRecognizer,
            context _: Context,
        ) {
            guard let stage = Stage(recognizer.state) else { return }
            Pinch.read(stage, factor: recognizer.scale).forEach(report)
        }
    }
#endif
