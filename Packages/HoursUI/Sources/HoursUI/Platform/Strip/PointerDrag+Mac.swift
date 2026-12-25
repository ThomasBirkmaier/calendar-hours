#if os(macOS)
    import Foundation

    /// A part of the way of a pressed pointer.
    struct PointerDrag {
        /// How far the pointer is.
        let stage: Stage
        /// How far it has gone to the right since the last part, in points.
        let way: Double
        /// When this was, in seconds since the start of the device.
        let time: TimeInterval
    }
#endif
