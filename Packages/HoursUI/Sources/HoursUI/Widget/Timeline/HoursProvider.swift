import HoursScreen
import WidgetKit

/// Gives the system the pages of a widget.
struct HoursProvider: TimelineProvider {
    /// Looks at the calendars.
    let reader: WidgetReader
    /// Whether the widget shows the present month alone, instead of the hours of the week.
    let isOfMonth: Bool

    func placeholder(in context: Context) -> HoursEntry {
        reader.placeholder(pageForm(context))
    }

    func getSnapshot(in context: Context, completion: @escaping @Sendable (HoursEntry) -> Void) {
        let needed = pageForm(context)
        let first = reader.placeholder(needed)
        Task { completion(await reader.timeline(needed).entries.first ?? first) }
    }

    func getTimeline(
        in context: Context,
        completion: @escaping @Sendable (Timeline<HoursEntry>) -> Void,
    ) {
        let needed = pageForm(context)
        Task { completion(await reader.timeline(needed)) }
    }

    private func pageForm(_ context: Context) -> WidgetPage.Form {
        context.family.shape.form(isOfMonth: isOfMonth)
    }
}
