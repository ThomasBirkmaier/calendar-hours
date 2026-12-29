import Foundation
import HoursScreen
import SwiftUI

extension Session {
    /// Does what a tap on some words asks for, and opens the page of the system settings with the
    /// calendar access or the one that says what the app stores when they ask for that.
    func take(_ tap: Tap, opening openURL: OpenURLAction) {
        take(tap) {
            let page = tap == .privacyPolicy ? URL.privacyPolicy : URL.calendarAccess
            if let page { openURL(page) }
        }
    }
}
