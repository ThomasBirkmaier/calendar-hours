public import SwiftUI
import WidgetKit

/// The days on site of this month, or its hours for somebody who does not use days on site.
///
/// The round widget has the year below the month.
public struct OnSiteWidget: Widget {
    /// The kind, the sizes and the content of the widget.
    public var body: some WidgetConfiguration {
        StaticConfiguration(
            kind: "month",
            provider: HoursProvider(reader: .device, topic: .month),
        ) { entry in
            WidgetFrame(page: entry.page)
        }
        .configurationDisplayName("This month")
        .description(WidgetFamily.wordsOfMonth)
        .supportedFamilies(WidgetFamily.ofDaysOnSite)
        .contentMarginsDisabled()
    }

    /// Creates the widget.
    public init() {
        // The system asks the provider for everything it shows.
    }
}
