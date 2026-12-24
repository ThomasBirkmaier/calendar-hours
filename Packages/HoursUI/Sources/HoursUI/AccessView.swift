import HoursCore
import HoursDevice
import SwiftUI

/// Says that the app may not read the calendars, or nothing when it may.
struct AccessView: View {
    /// The session that reads them.
    let session: Session

    var body: some View {
        let access = session.model.moment.access
        if access != .granted {
            Text(access.text)
        }
    }
}
