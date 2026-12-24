import HoursCore
import SwiftUI

/// Says why the app may not read the calendars, in place of everything else.
struct AccessView: View {
    /// The access that is not granted.
    let access: CalendarAccess

    var body: some View {
        Text(access.text)
            .accessibilityIdentifier("access")
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}
