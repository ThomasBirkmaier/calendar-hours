import Foundation
import HoursCore

extension SettingsChange {
    /// The present year and the next one, in which a new target can begin.
    private static let months = 24

    /// Whether it changes nothing but weekly targets.
    private var isTarget: Bool {
        switch self {
        case .target: true
        case .all(let changes): changes.allSatisfy(\.isTarget)
        case .role, .release, .title, .goal: false
        }
    }

    /// Returns a day, or the next Monday when it lies at a weekend.
    private static func workingDay(from day: Day) -> Day {
        let weekday = day.weekday
        let days = weekday.isWorkingDay ? 0 : Weekday.allCases.count - weekday.rawValue
        return day.advanced(by: days)
    }

    /// Finds the first working day that counts differently after the change.
    ///
    /// - Parameters:
    ///   - settings: What is on show before the change.
    ///   - facts: What is known before the change.
    ///   - time: When the person asks for the change.
    /// - Returns: The day, in the present year or later, or nil when the change belongs to no week.
    ///   Only weekly targets and a single holiday do.
    func firstDay(in settings: SettingsDocument, _ facts: Facts, at time: Date) -> Day? {
        if case .title(let change) = self, change.list == .holidays {
            return facts.titles(for: change.list, by: settings).content?
                .first { $0.option.title == change.title }?
                .days.first(where: \.weekday.isWorkingDay)
        }
        var next = settings
        guard isTarget, (try? apply(to: &next, at: time)) != nil else { return nil }
        let (before, after) = (settings.weeklyTargets, next.weeklyTargets)
        let first = Period(.year, containing: facts.moment.today).days.lowerBound.month
        return (0..<Self.months).lazy
            .map { first.advanced(by: $0).first }
            .first { before.target(on: $0) != after.target(on: $0) }
            .map(Self.workingDay)
    }
}
