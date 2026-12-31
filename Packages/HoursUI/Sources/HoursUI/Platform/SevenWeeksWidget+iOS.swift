#if os(iOS)
    public import SwiftUI
    import WidgetKit

    /// This week as one large number, with the six weeks before it as columns, on the Home Screen.
    public struct SevenWeeksWidget: Widget {
        /// The kind, the size and the content of the widget.
        public var body: some WidgetConfiguration {
            StaticConfiguration(
                kind: "weeks",
                provider: HoursProvider(reader: .device, topic: .weeks),
            ) { entry in
                // It has one size alone, and an arrangement of its own there.
                WidgetView(page: entry.page, shape: .weeks)
            }
            .configurationDisplayName("Seven weeks")
            .description("This week as one number, with the six weeks before it.")
            .supportedFamilies([.systemLarge])
            .contentMarginsDisabled()
        }

        /// Creates the widget.
        public init() {
            // The system asks the provider for everything it shows.
        }
    }
#endif
