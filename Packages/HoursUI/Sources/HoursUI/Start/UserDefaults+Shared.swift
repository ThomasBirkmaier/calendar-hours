import Foundation

extension UserDefaults {
    /// The storage on this device that the app and its widgets share.
    static var shared: UserDefaults {
        UserDefaults(suiteName: "group.com.thomasbirkmaier.calendar-hours") ?? .standard
    }
}
