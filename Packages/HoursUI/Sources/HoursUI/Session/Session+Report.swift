import os

extension Session {
    /// Notes that the settings could not be written.
    ///
    /// The app goes on with those that it has.
    static func report(_ error: any Error) {
        Logger(subsystem: "HoursUI", category: "session")
            .error("The settings could not be written: \(error)")
    }
}
