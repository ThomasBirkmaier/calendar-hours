#if os(macOS)
    import Foundation

    /// Calls for the next picture as often as the display shows one.
    @MainActor
    protocol FrameTimer {
        /// Begins to call, and forgets who was called before.
        ///
        /// - Parameter frame: Takes the seconds from now until the picture is seen.
        func start(_ frame: @escaping (TimeInterval) -> Void)

        /// Ends the calls.
        func stop()
    }
#endif
