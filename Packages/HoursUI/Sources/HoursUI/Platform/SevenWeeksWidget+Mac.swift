#if os(macOS)
    public import SwiftUI
    import WidgetKit

    /// Nothing, because the large widgets are for the Home Screen of the iPhone.
    public struct SevenWeeksWidget: Widget {
        /// No widget that the gallery could offer.
        public var body: some WidgetConfiguration { EmptyWidgetConfiguration() }

        /// Creates the widget.
        public init() {
            // There is nothing to prepare.
        }
    }
#endif
