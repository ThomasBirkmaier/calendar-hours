/// Why a weekly target cannot be set.
public enum WeeklyTargetError: Error {
    /// The target is less than nothing or more than a week has hours.
    case outsideAllowedRange
}
