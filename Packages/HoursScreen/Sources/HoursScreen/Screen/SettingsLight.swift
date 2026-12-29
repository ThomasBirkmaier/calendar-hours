public import Foundation
import HoursCore

/// What the settings are read about in a window, and how the light on the picture follows.
///
/// A window keeps it beside its `Screen`, because reading changes nothing there.
public struct SettingsLight: Hashable, Sendable {
    /// What is read.
    private struct Topic: Hashable {
        let question: Place.Question
        /// Whether its question is open, and not only its sentence below a pointer.
        let isOpen: Bool

        /// Creates the topic, or nil when the picture shows nothing of it.
        init?(_ question: Place.Question, isOpen: Bool) {
            guard !question.subjects.isEmpty else { return nil }
            (self.question, self.isOpen) = (question, isOpen)
        }

        /// Returns how much of a part of the picture is seen.
        func level(of part: Light.Part) -> Double {
            guard !question.subjects.contains(part) else { return 1 }
            // Without these nobody would know which days the others are.
            let isNeeded = part == .names || part == .scale
            return isOpen && !isNeeded ? Design.Light.asked : Design.Light.pointed
        }
    }

    private static let spring = Spring(duration: Design.Light.fades, bounce: 0)

    private var topic: Topic?
    private var levels: [Light.Part: Track] = [:]
    private var daysOff: [DayOff.Reason: Track] = [:]

    /// Creates the light of settings that are not read.
    public init() {}

    /// Reads what the settings of a window are about: the question that is open, or else the
    /// sentence below the pointer.
    ///
    /// On a phone the settings cover what they are about, so there everything stays lit.
    ///
    /// - Parameters:
    ///   - pointed: The question of this sentence, or nil when there is none.
    ///   - screen: The screen with the settings.
    ///   - moment: The moment at which the light sets out.
    public mutating func read(
        _ pointed: Place.Question?,
        on screen: Screen,
        at moment: Date,
    ) {
        guard screen.room.hasTitleBar, case .settings(let open) = screen.place.open else {
            read(nil, isOpen: false, at: moment)
            return
        }
        read(open ?? pointed, isOpen: open != nil, at: moment)
    }

    private mutating func read(_ question: Place.Question?, isOpen: Bool, at moment: Date) {
        let next = question.flatMap { Topic($0, isOpen: isOpen) }
        guard next != topic else { return }
        topic = next
        for part in Light.Part.allCases {
            levels[part, default: Track(at: 1)]
                .go(to: next?.level(of: part) ?? 1, by: Self.spring, at: moment, speed: nil)
        }
        if let reason = question?.reason { daysOff[reason] = daysOff[reason] ?? Track(at: 0) }
        for reason in daysOff.keys {
            daysOff[reason]?
                .go(
                    to: reason == question?.reason ? 1 : 0,
                    by: Self.spring,
                    at: moment,
                    speed: nil,
                )
        }
    }

    /// Lights everything for a while, because an answer has just changed the picture.
    public mutating func answer(at moment: Date) {
        guard let topic else { return }
        for part in levels.keys {
            levels[part]?.go(to: 1, by: Self.spring, at: moment, speed: nil)
            levels[part]?
                .plan(
                    topic.level(of: part),
                    by: Self.spring,
                    at: moment + Design.Light.afterAnswer,
                    after: moment,
                )
        }
    }

    /// Returns when the light changes no more, or the distant past when nothing changes at a
    /// moment.
    public func restsFrom(at moment: Date) -> Date {
        (Array(levels.values) + daysOff.values)
            .map { $0.restsFrom(at: moment) }
            .reduce(.distantPast, max)
    }

    /// Returns the light at a moment.
    public func light(at moment: Date) -> Light {
        Light(
            levels: levels.mapValues { $0.state(at: moment).value },
            daysOff: daysOff.mapValues { $0.state(at: moment).value },
        )
    }
}
