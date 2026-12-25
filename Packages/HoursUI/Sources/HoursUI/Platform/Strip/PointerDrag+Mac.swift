#if os(macOS)
    import Foundation
    import HoursScreen

    /// A part of the way of a pressed pointer.
    struct PointerDrag {
        /// How far the pointer is.
        let stage: Stage
        /// Where the pointer is, from the upper left corner of the strip.
        let spot: Spot
        /// How far it has gone to the right since the last part, in points.
        let way: Double
        /// When this was, in seconds since the start of the device.
        let time: TimeInterval
    }
#endif
