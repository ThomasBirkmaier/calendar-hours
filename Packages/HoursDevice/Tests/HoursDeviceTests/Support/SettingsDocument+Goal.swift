import Foundation
import HoursCore
import Testing

extension SettingsDocument {
    /// Sets an on-site goal of 60 percent now.
    mutating func setGoal() throws {
        setOnSiteGoal(try #require(OnSiteGoal(percent: 60)), at: .now)
    }
}
