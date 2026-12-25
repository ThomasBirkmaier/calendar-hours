import Foundation

#if os(iOS)
    import UIKit
#endif

extension URL {
    /// The page of the system settings on which a person gives the calendar access.
    @MainActor
    static var calendarAccess: URL? {
        #if os(iOS)
            URL(string: UIApplication.openSettingsURLString)
        #else
            URL(
                string:
                    "x-apple.systempreferences:com.apple.preference.security?Privacy_Calendars"
            )
        #endif
    }
}
