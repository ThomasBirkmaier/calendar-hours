public import Foundation
public import HoursCore

/// What a tap in the settings changes.
///
/// It says what the person wants and stores nothing. The app applies it to the settings that have
/// reached the device by then, which can be newer than those on show.
public enum SettingsChange: Hashable, Sendable {
    /// Gives a calendar of the device a role, or takes its role away.
    case role(RoleChange)
    /// Takes the role away from a calendar that is missing on the device.
    case release(CalendarDescription)
    /// Leaves an other calendar out, or shows it again.
    case other(OtherChange)
    /// Selects a title for a list, or clears its selection.
    case title(TitleChange)
    /// Sets the weekly target that applies from a month on, or removes it.
    case target(TargetChange)
    /// Sets the on-site goal, or removes it with nil.
    case goal(OnSiteGoal?)
    /// Makes several changes at once, one after the other.
    case all([Self])

    private static func set(
        _ goal: OnSiteGoal?,
        in settings: inout SettingsDocument,
        at time: Date,
    ) {
        if let goal {
            settings.setOnSiteGoal(goal, at: time)
        } else {
            settings.removeOnSiteGoal(at: time)
        }
    }

    /// Makes the change.
    ///
    /// - Parameters:
    ///   - settings: The settings.
    ///   - time: When the person asked for the change.
    /// - Throws: `WeeklyTargetError` for a weekly target that is not allowed. No page offers one.
    public func apply(
        to settings: inout SettingsDocument,
        at time: Date,
    ) throws(WeeklyTargetError) {
        switch self {
        case .role(let change): change.apply(to: &settings, at: time)
        case .release(let calendar): settings.assign(nil, to: calendar, at: time)
        case .other(let change): change.apply(to: &settings, at: time)
        case .title(let change): change.apply(to: &settings, at: time)
        case .target(let change): try change.apply(to: &settings, at: time)
        case .goal(let goal): Self.set(goal, in: &settings, at: time)
        case .all(let changes):
            for change in changes { try change.apply(to: &settings, at: time) }
        }
    }
}
