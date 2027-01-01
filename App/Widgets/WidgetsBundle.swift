import HoursUI
import SwiftUI
import WidgetKit

/// The widgets that the app offers.
@main
struct WidgetsBundle: WidgetBundle {
    var body: some Widget {
        HoursWidget()
        SevenWeeksWidget()
        OnSiteWidget()
        PeriodsWidget()
    }
}
