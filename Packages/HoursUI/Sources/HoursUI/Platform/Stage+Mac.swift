#if os(macOS)
    import AppKit

    extension Stage {
        /// Creates the stage of a recogniser, or nil as long as it waits.
        init?(_ state: NSGestureRecognizer.State) {
            switch state {
            case .began: self = .begins
            case .changed: self = .goesOn
            case .ended: self = .ends
            case .cancelled, .failed: self = .isLost
            default: return nil
            }
        }
    }
#endif
