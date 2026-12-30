#if os(macOS)
    extension StripScroll {
        /// Does nothing, because no scroll view has to go to its place here.
        ///
        /// Drawing the window at this point would only make the first picture of a glide late.
        static func sendOff() {
            // The hand of a Mac takes the place from here.
        }
    }
#endif
