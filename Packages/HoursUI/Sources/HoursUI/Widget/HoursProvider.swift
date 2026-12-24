import WidgetKit

/// Gives the widget its page, the same one at every time.
struct HoursProvider: TimelineProvider {
    /// The page of the widget at a time.
    struct Entry: TimelineEntry {
        /// From when on the system shows the page.
        let date: Date
    }

    /// Returns the pages from a time on: one that never has to be replaced.
    static func timeline(from time: Date) -> Timeline<Entry> {
        Timeline(entries: [Entry(date: time)], policy: .never)
    }

    func placeholder(in _: Context) -> Entry {
        Entry(date: .now)
    }

    func getSnapshot(in _: Context, completion: (Entry) -> Void) {
        completion(Entry(date: .now))
    }

    func getTimeline(in _: Context, completion: (Timeline<Entry>) -> Void) {
        completion(Self.timeline(from: .now))
    }
}
