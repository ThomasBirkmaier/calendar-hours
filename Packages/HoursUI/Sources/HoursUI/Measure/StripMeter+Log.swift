import os

extension StripMeter {
    /// Writes a result to the log of the system, where everybody may read it.
    func write(_ result: String) {
        Logger(subsystem: "HoursUI", category: "measure").notice("\(result, privacy: .public)")
    }
}
