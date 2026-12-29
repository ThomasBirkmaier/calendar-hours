#if os(macOS)
    public import SwiftUI
    import WidgetKit

    /// Nothing, because a Mac has no round widgets.
    public struct PeriodsWidget: Widget {
        /// No widget that the gallery could offer.
        public var body: some WidgetConfiguration { EmptyWidgetConfiguration() }

        /// Creates the widget.
        public init() {
            // There is nothing to prepare.
        }
    }
#endif
