public import SwiftUI
import WidgetKit

/// The hours of this week, and beside them those of the month and of the year.
public struct HoursWidget: Widget {
    /// The kind, the sizes and the content of the widget.
    public var body: some WidgetConfiguration {
        StaticConfiguration(
            kind: "hours",
            provider: HoursProvider(reader: .device, form: nil),
        ) { entry in
            WidgetFrame(page: entry.page, isOfMonth: false)
        }
        .configurationDisplayName("Hours")
        .description("Your hours of this week with their target.")
        .supportedFamilies(WidgetFamily.ofHours)
        .contentMarginsDisabled()
    }

    /// Creates the widget.
    public init() {
        // The system asks the provider for everything it shows.
    }
}
