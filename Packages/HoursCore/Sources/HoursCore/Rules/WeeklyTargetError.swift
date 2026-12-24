/// Why a weekly target cannot be set.
public enum WeeklyTargetError: Error {
    /// The target is less than nothing, more than a week has hours or no multiple of the step.
    case notAllowed
}
