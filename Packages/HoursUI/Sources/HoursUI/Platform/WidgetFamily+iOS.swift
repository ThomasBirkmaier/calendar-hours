#if os(iOS)
    import WidgetKit

    extension WidgetFamily {
        /// The sizes of the widget with the hours.
        static let ofHours = [
            Self.systemSmall, .systemMedium, .systemLarge, .accessoryRectangular,
            .accessoryCircular, .accessoryInline,
        ]
        /// The sizes of the widget with the days on site.
        static let ofDaysOnSite = [Self.systemSmall, .accessoryCircular]
        /// What the gallery says about it.
        static let wordsOfMonth = "Your figures of this month. The round widget adds the year."

        /// The arrangement that belongs to the size.
        var shape: WidgetShape {
            switch self {
            case .systemMedium: .medium
            case .systemLarge: .large
            case .accessoryRectangular: .rectangle
            case .accessoryCircular: .circle
            case .accessoryInline: .line
            default: .small
            }
        }
    }
#endif
