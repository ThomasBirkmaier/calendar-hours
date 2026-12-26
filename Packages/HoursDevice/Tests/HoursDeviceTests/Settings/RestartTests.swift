import Foundation
import HoursCore
import Testing

@testable import HoursDevice

@MainActor
@Suite("Quit the app and start it again")
struct RestartTests {
    private let device = FakeStorage()
    private let account = FakeStorage(isClosed: true)

    /// Returns the settings of an app that starts after another one made a change and was quit.
    private func restarted(
        after edit: (inout SettingsDocument) -> Void
    ) throws -> SettingsDocument {
        try SettingsStore(device: device, account: account).change(edit)
        return SettingsStore(device: device, account: account).document
    }

    private func titles(in list: TitleList, afterSelecting title: String) throws -> Set<EventTitle>
    {
        try restarted { $0.select(EventTitle(title), in: list, isSelected: true, at: .now) }
            .titles(in: list)
    }

    @Test
    func `[SR-73bb906900a3/AK-zb1m] a calendar keeps its role`() throws {
        let office = FakeStore.work
        let settings = try restarted { $0.assign(.work, to: office.description, at: .now) }
        #expect(CalendarAssignment(settings, calendars: [office]).roles == [office.id: .work])
    }

    @Test
    func `[SR-bf6a1a07eceb/AK-d9q7] a commute title stays one`() throws {
        let title = "Office commute"
        #expect(try titles(in: .commute, afterSelecting: title) == [EventTitle(title)])
    }

    @Test
    func `[SR-402f3c572567/AK-v521] a non-working holiday stays one`() throws {
        let title = "Good Friday"
        #expect(try titles(in: .holidays, afterSelecting: title) == [EventTitle(title)])
    }

    @Test
    func `[SR-fe5adc101f1a/AK-cddt] a sick title stays one`() throws {
        let title = "Sick"
        #expect(try titles(in: .sickness, afterSelecting: title) == [EventTitle(title)])
    }

    @Test
    func `[SR-48a4cedc4c57/AK-gj9q] a calendar stays left out`() throws {
        #expect(try restarted { $0.leaveOutGarden() }.leavesOutGarden)
    }
}
