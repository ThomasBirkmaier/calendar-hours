import Foundation
import HoursCore

extension SettingsChange {
    /// What some rules make of a day.
    private struct Meaning: Equatable {
        let target: Duration?
        let attendance: DayRecord.Attendance?
    }

    /// The years in which a new target can begin.
    private static let years = 2

    /// Whether it changes nothing but weekly targets.
    private var isTarget: Bool {
        switch self {
        case .target: true
        case .all(let changes): changes.allSatisfy(\.isTarget)
        case .role, .release, .other, .title, .goal: false
        }
    }

    /// Finds the first day whose target hours or attendance are others after the change.
    ///
    /// A new target changes no day that is off anyway, and a holiday none that is off for another
    /// reason as well.
    ///
    /// - Parameters:
    ///   - settings: What is on show before the change.
    ///   - facts: What is known before the change.
    ///   - time: When the person asks for the change.
    /// - Returns: The day, in the present year or later, or nil when nothing changes or the change
    ///   belongs to no week. Only weekly targets and a single holiday do.
    func firstDay(in settings: SettingsDocument, _ facts: Facts, at time: Date) -> Day? {
        var next = settings
        guard (try? apply(to: &next, at: time)) != nil, let snapshot = facts.snapshot.content,
            let old = facts.rules(by: settings).content, let new = facts.rules(by: next).content
        else { return nil }
        // The hours of a day do not change its target, and there are many more of them.
        let events = isTarget ? snapshot.allDayEvents : snapshot.events
        let clock = snapshot.clock
        return days(from: old, to: new, facts, settings)
            .first { day in
                day.weekday.isWorkingDay
                    && meaning(of: day, in: events, clock, old)
                        != meaning(of: day, in: events, clock, new)
            }
    }

    /// Returns the days that the change is about, whatever else they are.
    private func days(
        from old: EvaluationRules,
        to new: EvaluationRules,
        _ facts: Facts,
        _ settings: SettingsDocument,
    ) -> [Day] {
        if case .title(let change) = self, change.list == .holidays {
            return facts.titles(for: change.list, by: settings).content?
                .first { $0.option.title == change.title }?
                .days ?? []
        }
        // While a calendar for days off is missing, no target is on show.
        guard isTarget, new.knows(.targetHours) else { return [] }
        let year = Period(.year, containing: facts.moment.today)
        return (0..<Self.years).flatMap { year.advanced(by: $0).days }
            .filter { old.targets.target(on: $0) != new.targets.target(on: $0) }
    }

    /// Returns what a day means by some rules.
    ///
    /// It looks only at the events of this day, because a whole evaluation takes longer than a
    /// frame.
    private func meaning(
        of day: Day,
        in events: [CalendarEvent],
        _ clock: DayClock,
        _ rules: EvaluationRules,
    ) -> Meaning {
        let hours = clock.interval(of: day)
        let touching = events.filter { event in
            switch event.time {
            case .timed(let time): time.intersects(hours)
            case .allDay(let days): days.contains(day)
            }
        }
        let record = Evaluation(of: [day...day], events: touching, rules: rules, clock: clock)
            .record(of: day)
        return Meaning(target: record?.target, attendance: record?.attendance)
    }
}
