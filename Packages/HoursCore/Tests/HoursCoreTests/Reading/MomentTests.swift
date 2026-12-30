import Foundation
import HoursCore
import Testing

@Suite("What is true right now")
struct MomentTests {
    private static let berlin = DayClock(timeZone: .init(identifier: "Europe/Berlin") ?? .gmt)
    private static let auckland = DayClock(timeZone: .init(identifier: "Pacific/Auckland") ?? .gmt)

    /// The start of 13 January 2027 in Berlin.
    private static let time = berlin.start(of: .wednesday)

    /// Returns a reading that was made in Berlin on Monday, 11 January 2027.
    private static func reading(access: CalendarAccess) -> Reading {
        let store = ChangingStore()
        store.content.access = access
        let days = Period(.week, containing: .monday).days
        let start = berlin.start(of: .monday)
        let snapshot = Snapshot(of: [days], clock: berlin, at: start, in: store)
        return Reading(snapshot, settings: SettingsDocument())
    }

    @Test
    func `[SR-711d4f855784/AK-nwr4] the day is the one in the time zone of the device`() {
        let moment = Moment(at: Self.time - 1, clock: Self.berlin, access: .granted)
        #expect(moment.today == .tuesday)
        #expect(moment.clock == Self.berlin)
        let there = Moment(at: Self.time - 1, clock: Self.auckland, access: .granted)
        #expect(there.today == .wednesday)
    }

    @Test
    func `a missing access is known without a reading`() {
        let causes = [CalendarAccess.granted, .undecided, .denied]
            .map { Moment(at: Self.time, clock: Self.berlin, access: $0).missingAccess }
        #expect(causes == [nil, .accessUndecided, .accessDenied])
    }

    @Test
    func `a reading counts on a later day as well`() {
        let moment = Moment(at: Self.time, clock: Self.berlin, access: .granted)
        #expect(moment.confirms(Self.reading(access: .granted)))
    }

    @Test
    func `a reading does not count in another time zone`() {
        let moment = Moment(at: Self.time, clock: Self.auckland, access: .granted)
        #expect(!moment.confirms(Self.reading(access: .granted)))
    }

    @Test(arguments: [CalendarAccess.undecided, .granted, .denied])
    func `a reading does not count after a change of the access`(before: CalendarAccess) {
        for now in [CalendarAccess.undecided, .granted, .denied] {
            let moment = Moment(at: Self.time, clock: Self.berlin, access: now)
            #expect(moment.confirms(Self.reading(access: before)) == (now == before))
        }
    }
}
