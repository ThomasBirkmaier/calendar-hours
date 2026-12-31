#if os(iOS)
    public import SwiftUI
    import WidgetKit

    /// One figure each for this week, this month and this year, on the Lock Screen: the attendance
    /// rates, or the hours for somebody who does not use days on site.
    public struct PeriodsWidget: Widget {
        /// The kind, the size and the content of the widget.
        public var body: some WidgetConfiguration {
            StaticConfiguration(
                kind: "periods",
                provider: HoursProvider(reader: .device, topic: .periods),
            ) { entry in
                WidgetFrame(page: entry.page)
            }
            .configurationDisplayName("Week, month and year")
            .description("Your figures of this week, this month and this year.")
            .supportedFamilies([.accessoryCircular])
            .contentMarginsDisabled()
        }

        /// Creates the widget.
        public init() {
            // The system asks the provider for everything it shows.
        }
    }
#endif
