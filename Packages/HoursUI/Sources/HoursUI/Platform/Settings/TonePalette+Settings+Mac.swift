#if os(macOS)
    import SwiftUI

    extension TonePalette {
        private static let settings: Grey = (0xF8, 0x17)

        /// The background of the settings in a window of their own.
        ///
        /// In the dark no shadow would part black from the black of the window behind it.
        var settings: Color { color(of: Self.settings) }
    }
#endif
