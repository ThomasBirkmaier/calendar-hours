import Foundation
import HoursCore

/// Another weekly target from the first day of a month on.
public struct TargetChange: Hashable, Sendable {
    /// The target, or nil when none starts with the month any more.
    let target: Duration?
    /// The month.
    let month: Month

    /// Makes the change.
    func apply(
        to settings: inout SettingsDocument,
        at time: Date,
    ) throws(WeeklyTargetError) {
        if let target {
            try settings.setTarget(target, from: month, at: time)
        } else {
            settings.removeTarget(from: month, at: time)
        }
    }
}
