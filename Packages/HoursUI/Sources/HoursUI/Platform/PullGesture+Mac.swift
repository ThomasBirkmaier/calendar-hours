#if os(macOS)
    import AppKit
    import HoursScreen
    import SwiftUI

    /// Hands on what a pressed pointer above the strip does.
    struct PullGesture: NSGestureRecognizerRepresentable {
        /// Takes a part of the movement.
        let report: (Drag) -> Void

        func makeCoordinator(converter _: CoordinateSpaceConverter) -> DragReader {
            DragReader()
        }

        func makeNSGestureRecognizer(context _: Context) -> NSPanGestureRecognizer {
            NSPanGestureRecognizer()
        }

        func handleNSGestureRecognizerAction(
            _ recognizer: NSPanGestureRecognizer,
            context: Context,
        ) {
            guard let stage = Stage(recognizer.state) else { return }
            let converter = context.converter
            let way = converter.localTranslation ?? .zero
            let speed = converter.localVelocity ?? .zero
            context.coordinator.read(stage, way: way, speed: speed).forEach(report)
        }
    }
#endif
