import Foundation
import HoursCore

@testable import HoursScreen

/// The moment at which the tests start.
let start = Date(timeIntervalSinceReferenceDate: 800_000_000)
/// The time of a frame at 120 frames per second.
let frame = 1.0 / 120
/// How much faster than a hand the strip goes at most, between two weeks that hold the cursor.
let fastest = 1.6

extension SettingsDocument {
    /// Settings with nothing but a commute title, so days on site are used.
    static let withCommute: Self = {
        var settings = Self()
        settings.select(EventTitle("Commute"), in: .commute, isSelected: true, at: .now)
        return settings
    }()
}

extension Place {
    /// Creates the place in the week of today for somebody who uses days on site.
    init(today: Day) {
        self.init(today: today, countsDaysOnSite: true)
    }

    /// Creates the same place on which some things have been tapped one after the other.
    init(today: Day, after taps: [Open]) {
        self.init(today: today)
        for open in taps { tap(open, today: today) }
    }
}

extension Screen {
    /// The strip as VoiceOver offers it, before the first reading.
    var strip: StripValue { StripValue(place, Self.facts(on: today, .withCommute), .british) }

    /// Creates a screen of a large iPhone on a day, by default Wednesday, 14 October 2026 and for
    /// somebody who uses days on site.
    static func on(
        _ today: Day = Day(14, 10, 2_026),
        _ settings: SettingsDocument = .withCommute,
    ) -> Self {
        Self(facts(on: today, settings), room: Room(size: Size(width: 440, height: 860)))
    }

    /// Returns what is known on a day before the first reading.
    private static func facts(on today: Day, _ settings: SettingsDocument) -> Facts {
        let clock = DayClock(timeZone: .current)
        let moment = Moment(at: clock.start(of: today), clock: clock, access: .granted)
        return Facts(nil, by: settings, at: moment)
    }

    /// Whether the figures tell of the week under the cursor.
    func tellsOfWeekUnderCursor(at moment: Date) -> Bool {
        Weeks.number(of: day(at: moment)) == Int(pose(at: moment).week.rounded())
    }

    /// Whether everything comes to rest where the place wants it, soon after a moment.
    func rests(soonAfter moment: Date, within seconds: Double = 3) -> Bool {
        // The fingers of the tests leave up to 0.1 s after the moment, which begins the last way.
        let last = moment + 0.1
        let rest = max(restsFrom(at: last), last)
        return rest < moment + seconds && pose(at: rest) == Pose(at: place)
            && day(at: rest) == place.day
    }

    /// Drags along a direction in one go and lifts the finger with a speed.
    mutating func drag(
        along axis: Drag.Axis,
        by way: Double,
        speed: Double,
        at moment: Date = start,
    ) {
        drag(.begins(axis), at: moment)
        drag(.moves(way), at: moment + 0.1)
        drag(.ends(speed: speed), at: moment + 0.1)
    }
}
