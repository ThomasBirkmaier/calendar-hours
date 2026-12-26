import Foundation
import HoursScreen
import SwiftUI

extension Session {
    /// Does what a tap on some words beside the settings asks for, and opens the page of the system
    /// settings with the calendar access when they ask for that.
    func take(_ tap: Tap, opening openURL: OpenURLAction) {
        if screen.room.hasTitleBar, case .step(.tap(.settings(let question))) = tap {
            if hold.meansButton(at: now()) { callSettings(question) }
            return
        }
        take(tap) {
            if let page = URL.calendarAccess { openURL(page) }
        }
    }
}
