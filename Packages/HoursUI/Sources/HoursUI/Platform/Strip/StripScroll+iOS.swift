#if os(iOS)
    import QuartzCore

    extension StripScroll {
        /// Lets the scroll view go to the place that it was told, before anything else happens.
        static func sendOff() {
            CATransaction.flush()
        }
    }
#endif
