#if os(macOS)
    import WidgetKit

    extension WidgetFamily {
        /// The sizes of the widget with the hours.
        static let ofHours = [Self.systemSmall, .systemMedium]
        /// The sizes of the widget with the days on site.
        static let ofDaysOnSite = [Self.systemSmall]
        /// What the gallery says about it.
        static let wordsOfMonth = "Your figures of this month."

        /// The arrangement that belongs to the size.
        var shape: WidgetShape { self == .systemMedium ? .medium : .small }
    }
#endif
