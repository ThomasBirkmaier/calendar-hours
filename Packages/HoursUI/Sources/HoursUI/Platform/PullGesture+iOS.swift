#if os(iOS)
    import HoursScreen
    import SwiftUI

    /// Hands on what a finger above the strip does.
    struct PullGesture: UIGestureRecognizerRepresentable {
        /// Takes a part of the movement.
        let report: (Drag) -> Void

        func makeCoordinator(converter _: CoordinateSpaceConverter) -> DragReader {
            DragReader()
        }

        func makeUIGestureRecognizer(context _: Context) -> UIPanGestureRecognizer {
            let recognizer = UIPanGestureRecognizer()
            // The second finger zooms.
            recognizer.maximumNumberOfTouches = 1
            return recognizer
        }

        func handleUIGestureRecognizerAction(
            _ recognizer: UIPanGestureRecognizer,
            context: Context,
        ) {
            guard let stage = Stage(recognizer.state) else { return }
            let converter = context.converter
            let way = converter.localTranslation ?? .zero
            let speed = converter.localVelocity ?? .zero
            context.coordinator
                .read(stage, at: converter.localLocation, way: way, speed: speed)
                .forEach(report)
        }
    }
#endif
