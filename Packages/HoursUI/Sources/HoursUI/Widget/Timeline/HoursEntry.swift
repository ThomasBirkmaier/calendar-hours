import Foundation
import HoursScreen
import WidgetKit

/// What a widget shows from a time on, until the next entry.
struct HoursEntry: TimelineEntry {
    /// From when on the system shows the page.
    let date: Date
    /// The figures and the words.
    let page: WidgetPage
}
