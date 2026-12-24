public import SwiftUI
import WidgetKit

/// The widget for the Home Screen of the iPhone and the desktop of the Mac.
public struct HoursWidget: Widget {
    /// The kind, the sizes and the content of the widget.
    public var body: some WidgetConfiguration {
        StaticConfiguration(kind: "hours", provider: HoursProvider()) { _ in
            Text("Calendar Hours")
                .containerBackground(.background, for: .widget)
        }
        .configurationDisplayName("Calendar Hours")
        .supportedFamilies([.systemSmall])
    }

    /// Creates the widget.
    public init() {
        // The system asks the provider for everything it shows.
    }
}
