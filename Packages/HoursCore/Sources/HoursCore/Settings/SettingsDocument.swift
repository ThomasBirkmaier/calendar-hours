public import Foundation

/// Everything that the user has set, in a form that devices exchange and merge.
///
/// Each single choice carries its own time. When two devices changed different choices without a
/// connection, both changes survive; of two changes to the same choice, the later one does. None
/// counts that is not later than the last deletion of all settings.
public struct SettingsDocument: Hashable, Sendable {
    /// What is stored for a calendar that is left out.
    private static let hidden = "hidden"

    private var choices: [SettingKey: Choice] = [:]

    /// When the user last deleted all settings, on whichever device, in milliseconds since 1970, or
    /// nil when that has never happened.
    ///
    /// It is stored beside the settings and not in them: a device that comes back late can replace
    /// newer settings in iCloud by its own older ones, and a time inside of them would be lost. The
    /// choices that it ends go when this document is merged.
    public var deleted: Int?

    /// Whether nothing is stored but maybe the time of a deletion.
    ///
    /// A choice that the user took back is stored, with the names that it holds.
    public var isEmpty: Bool { choices.isEmpty }

    /// The calendars that have a role, whether this device has them or not.
    public var assignedCalendars: [CalendarDescription: CalendarRole] {
        values(\.calendar) { CalendarRole(rawValue: $0) }
    }

    /// The calendars that the user has left out, whether this device has them or not.
    ///
    /// One that has a role as well counts by its role.
    public var leftOutCalendars: Set<CalendarDescription> {
        Set(leftOutChoices.filter(\.value).keys)
    }

    /// Whether each calendar that the user has left out or shown again is left out now.
    ///
    /// What only a later version of the app can read leaves none out.
    var leftOutChoices: [CalendarDescription: Bool] {
        choices.reduce(into: [:]) { result, choice in
            if let calendar = choice.key.leftOutCalendar {
                result[calendar] = choice.value.value == Self.hidden
            }
        }
    }

    /// The weekly targets.
    public var weeklyTargets: WeeklyTargets {
        WeeklyTargets(byStartMonth: values(\.startMonth) { Int($0).map { .seconds($0) } })
    }

    /// The attendance rate that the user wants to reach in every month, or nil without a goal.
    ///
    /// It stays set without a commute calendar. Whether it counts is said by `daysOnSite`.
    public var onSiteGoal: OnSiteGoal? {
        choices[.onSiteGoal]?.value.flatMap { Int($0) }.flatMap(OnSiteGoal.init)
    }

    /// Whether a later version of the app stored a choice that this version cannot read.
    ///
    /// Such a choice is kept, but has no effect here.
    public var hasUnreadableChoice: Bool {
        let titles = TitleList.allCases.map { titles(in: $0).count }.reduce(0, +)
        let calendars = assignedCalendars.count + leftOutCalendars.count
        let read = calendars + weeklyTargets.byStartMonth.count + titles
        let chosen = choices.values.count { $0.value != nil }
        return chosen > read + (onSiteGoal == nil ? 0 : 1)
    }

    /// The calendars that the user gave a role or took one from.
    ///
    /// There is none only as long as nobody has made such a choice, on whichever device, or none
    /// since the last deletion of all settings. Leaving a calendar out is not one: it says nothing
    /// about a role.
    public var decidedCalendars: Set<CalendarDescription> {
        Set(choices.keys.compactMap(\.calendar))
    }

    /// Creates a document without any choice.
    public init() {}

    /// Reads a document from its stored form.
    ///
    /// Settings that this version no longer has are left out. They would otherwise look like those
    /// of a later version for ever.
    ///
    /// - Throws: `DecodingError` when the data is no stored document.
    public init(stored: Data) throws {
        let document = try JSONDecoder().decode(StoredSettings.self, from: stored)
        let current = document.choices.filter { !$0.key.isRetired }
        choices = Dictionary(current.map { ($0.key, $0.choice) }) { $0.merged(with: $1) }
    }

    /// Returns the form in which the document is stored and sent, without the time of a deletion.
    ///
    /// Equal documents can differ in it, because a text can be written in more than one way.
    ///
    /// - Throws: `EncodingError` when the document cannot be written.
    public func stored() throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        let sorted = choices.sorted { $0.key < $1.key }
        return try encoder.encode(StoredSettings(choices: sorted.map { .init($0.key, $0.value) }))
    }

    /// Returns the titles that the user has selected for a list.
    public func titles(in list: TitleList) -> Set<EventTitle> {
        let selected = choices.filter { $0.key.isTitle(in: list) }.compactMap(\.value.value)
        return Set(selected.map(EventTitle.init))
    }

    /// Gives a calendar of the device a role, or takes its role away with nil.
    ///
    /// The choice replaces those that other devices made for the same calendar. It also ends each
    /// choice to leave the calendar out.
    public mutating func assign(
        _ role: CalendarRole?,
        to calendar: DeviceCalendar,
        in assignment: CalendarAssignment,
        at time: Date,
    ) {
        for name in assignment.names(of: calendar) {
            assign(role, to: name, at: time)
        }
        for name in assignment.namesLeavingOut(calendar) {
            endLeavingOut(name, at: time)
        }
    }

    /// Gives a calendar a role, or takes its role away with nil, whether the device has it or not.
    ///
    /// This is the way to release a missing calendar. For a calendar of the device, other devices
    /// may have set the role under another name, which only its assignment knows.
    public mutating func assign(
        _ role: CalendarRole?,
        to calendar: CalendarDescription,
        at time: Date,
    ) {
        choose(role?.rawValue, for: SettingKey(roleOf: calendar), at: time)
        endLeavingOut(calendar, at: time)
    }

    /// Leaves a calendar of the device out, or shows it again with false.
    ///
    /// The choice replaces those that other devices made for the same calendar.
    public mutating func leaveOut(
        _ calendar: DeviceCalendar,
        _ isLeftOut: Bool,
        in assignment: CalendarAssignment,
        at time: Date,
    ) {
        for name in assignment.namesLeavingOut(calendar) {
            choose(isLeftOut ? Self.hidden : nil, for: SettingKey(leavingOut: name), at: time)
        }
    }

    /// Selects a title for a list, or clears its selection.
    public mutating func select(
        _ title: EventTitle,
        in list: TitleList,
        isSelected: Bool,
        at time: Date,
    ) {
        choose(isSelected ? title.text : nil, for: SettingKey(title, in: list), at: time)
    }

    /// Sets the weekly target that applies from the first day of a month, to the second.
    ///
    /// - Throws: `WeeklyTargetError` when the target lies outside `WeeklyTargets.range` or is no
    ///   multiple of `WeeklyTargets.step`.
    public mutating func setTarget(
        _ target: Duration,
        from month: Month,
        at time: Date,
    ) throws(WeeklyTargetError) {
        guard let seconds = WeeklyTargets.seconds(of: target) else { throw .notAllowed }
        choose(String(seconds), for: SettingKey(targetFrom: month), at: time)
    }

    /// Removes the weekly target that starts with a month, so the one before it applies longer.
    public mutating func removeTarget(from month: Month, at time: Date) {
        choose(nil, for: SettingKey(targetFrom: month), at: time)
    }

    /// Sets the on-site goal.
    public mutating func setOnSiteGoal(_ goal: OnSiteGoal, at time: Date) {
        choose(String(goal.percent), for: .onSiteGoal, at: time)
    }

    /// Removes the on-site goal.
    public mutating func removeOnSiteGoal(at time: Date) {
        choose(nil, for: .onSiteGoal, at: time)
    }

    /// Deletes everything that is set, for all devices.
    ///
    /// The time of the deletion is later than every choice in this document and than the last
    /// deletion, even when the clock of this device is behind.
    public mutating func deleteAll(at time: Date) {
        let known = choices.values.map(\.changed) + [deleted.map { $0 &+ 1 }].compactMap(\.self)
        deleted = ([Choice.milliseconds(of: time)] + known).max()
        choices = [:]
    }

    /// Returns this document with the later choice of both documents for each single setting, and
    /// without those that the later deletion of both ends.
    public func merged(with other: Self) -> Self {
        var result = self
        result.choices.merge(other.choices) { $0.merged(with: $1) }
        result.deleted = [deleted, other.deleted].compactMap(\.self).max()
        if let end = result.deleted {
            result.choices = result.choices.filter { $0.value.changed > end }
        }
        return result
    }

    /// Forgets that a calendar is left out, so that it is shown once it has no role any more.
    ///
    /// Without such a choice none is stored: it would come before one that another device made for
    /// the same calendar under another name.
    private mutating func endLeavingOut(_ calendar: CalendarDescription, at time: Date) {
        let key = SettingKey(leavingOut: calendar)
        if choices[key]?.value != nil { choose(nil, for: key, at: time) }
    }

    private mutating func choose(_ value: String?, for key: SettingKey, at time: Date) {
        choices[key] = Choice(value, at: time, replacing: choices[key], after: deleted)
    }

    /// Returns the values of one kind of setting, without those that this version cannot read.
    private func values<Name: Hashable, Value>(
        _ name: (SettingKey) -> Name?,
        _ read: (String) -> Value?,
    ) -> [Name: Value] {
        choices.reduce(into: [:]) { result, choice in
            if let setting = name(choice.key), let value = choice.value.value.flatMap(read) {
                result[setting] = value
            }
        }
    }
}
