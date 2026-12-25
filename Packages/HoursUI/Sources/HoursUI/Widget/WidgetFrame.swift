import HoursScreen
import SwiftUI
import WidgetKit

/// Finds out in which size the system shows a widget.
struct WidgetFrame: View {
    /// The figures and the words.
    let page: WidgetPage
    @Environment(\.widgetFamily)
    private var family

    var body: some View {
        WidgetView(page: page, shape: family.shape)
    }
}
