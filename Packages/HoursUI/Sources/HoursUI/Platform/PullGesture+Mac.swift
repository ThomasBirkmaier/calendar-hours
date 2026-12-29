#if os(macOS)
    import AppKit
    import HoursScreen
    import SwiftUI

    /// Hands on what a pressed pointer above the strip does.
    struct PullGesture: NSGestureRecognizerRepresentable {
        /// Lets the button under the pointer go on, which else would not hear of the press.
        final class Neighbour: NSObject, NSGestureRecognizerDelegate {
            /// Reads the movement.
            let reader = DragReader()

            func gestureRecognizer(
                _: NSGestureRecognizer,
                shouldRecognizeSimultaneouslyWith _: NSGestureRecognizer,
            ) -> Bool {
                true
            }

            deinit {
                // Nothing has to be given back.
            }
        }

        /// Takes a part of the movement.
        let report: (Drag) -> Void

        func makeCoordinator(converter _: CoordinateSpaceConverter) -> Neighbour {
            Neighbour()
        }

        func makeNSGestureRecognizer(context: Context) -> PointerRecognizer {
            let recognizer = PointerRecognizer()
            recognizer.delegate = context.coordinator
            return recognizer
        }

        func handleNSGestureRecognizerAction(
            _ recognizer: PointerRecognizer,
            context: Context,
        ) {
            guard let stage = Stage(recognizer.state) else { return }
            let converter = context.converter
            let way = converter.localTranslation ?? .zero
            let speed = converter.localVelocity ?? .zero
            context.coordinator.reader
                .read(stage, at: converter.localLocation, way: way, speed: speed)
                .forEach(report)
        }
    }
#endif
