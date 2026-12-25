import HoursScreen
public import SwiftUI
import WidgetKit

/// The days on site of this month, or its hours for somebody who does not use days on site.
public struct OnSiteWidget: Widget {
    /// The kind, the sizes and the content of the widget.
    public var body: some WidgetConfiguration {
        StaticConfiguration(
            kind: "month",
            // Only the page of the medium widget has the month.
            provider: HoursProvider(reader: .device, form: .medium),
        ) { entry in
            WidgetFrame(page: entry.page, isOfMonth: true)
        }
        .configurationDisplayName("This month")
        .description("Your days on site of this month, or its hours.")
        .supportedFamilies(WidgetFamily.ofDaysOnSite)
        .contentMarginsDisabled()
    }

    /// Creates the widget.
    public init() {
        // The system asks the provider for everything it shows.
    }
}
