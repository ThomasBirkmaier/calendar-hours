import Foundation
import HoursCore
import HoursDevice
import Testing

@testable import HoursUI

@MainActor
@Suite("When the app asks for new widgets", .timeLimit(.minutes(1)))
struct WidgetRenewalTests {
    private let test: TestSession
    private let renewals = Renewals()
    private let clock = WaitClock()

    private var session: Session { test.session }

    init() throws {
        test = try TestSession()
        test.session.renewWidgets = renewals.add
    }

    /// Follows the widgets while something happens.
    private func follow(_ act: () async throws -> Void) async rethrows {
        let following = Task { await session.followWidgets(on: clock) }
        await renewals.reach(1)
        try await act()
        following.cancel()
        await following.value
    }

    @Test
    func `the start renews them`() async {
        await follow { #expect(renewals.count == 1) }
    }

    @Test
    func `a change outside of the app renews them`() async throws {
        try await follow {
            try await clock.go(on: .seconds(1))
            session.model.refresh()
            await renewals.reach(2)
            #expect(renewals.count == 2)
        }
    }

    @Test
    func `many changes of a setting renew them once and none is lost`() async throws {
        try await follow {
            for hours in 30...38 {
                try session.desk.store.change { settings in
                    try settings.setTarget(.hours(hours), from: Month(1, of: 2_027), at: .now)
                }
                await Task.yield()
            }
            #expect(renewals.count == 1)
            try await clock.go(on: .seconds(1))
            await renewals.reach(2)
            try await clock.go(on: .seconds(1))
            #expect(renewals.count == 2)
        }
    }

    @Test
    func `a step to another week leaves them alone`() async throws {
        try await follow {
            session.model.period = Period(.week, containing: .january(4))
            try await clock.go(on: .seconds(1))
            #expect(renewals.count == 1)
        }
    }

    @Test
    func `they are renewed once when the app leaves the front and may be stopped`() {
        session.comes(toFront: true)
        let before = renewals.count
        // The system tells it first of an app that is inactive and then of one in the background.
        session.comes(toFront: false)
        session.comes(toFront: false)
        let expected = before + (AppFront.stopsBehind ? 1 : 0)
        #expect(renewals.count == expected)
        session.comes(toFront: true)
        #expect(renewals.count == expected)
    }
}
