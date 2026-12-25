#if os(macOS)
    import AppKit

    extension NSEvent {
        /// The number that both ends of a click have in common, or nil for every other event.
        var click: Int? {
            switch type {
            case .leftMouseDown, .leftMouseUp: eventNumber
            default: nil
            }
        }
    }
#endif
