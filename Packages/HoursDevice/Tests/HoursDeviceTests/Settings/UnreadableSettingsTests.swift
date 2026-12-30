import Foundation
import HoursCore
import Testing

@testable import HoursDevice

@MainActor
@Suite("Settings that are not readable", .timeLimit(.minutes(1)))
struct UnreadableSettingsTests {
    private static let name = "settings"
    private static let secondName = "settings-unreadable"
    private static let damaged = Data("{".utf8)

    private let device = FakeStorage()
    private let account = FakeStorage()

    @Test
    func `[SR-ff241bc3f75d/AK-fh0g] damaged settings are kept under a second name`() throws {
        device.set(Self.damaged, forKey: Self.name)
        let store = SettingsStore(device: device, account: account)
        #expect(store.document == SettingsDocument())
        try store.change { try $0.setGoal() }
        #expect(SettingsDocument(in: device).onSiteGoal?.percent == 60)
        #expect(device.object(forKey: Self.secondName) as? Data == Self.damaged)
    }

    @Test
    func `[SR-ff241bc3f75d/AK-hxg2] a value of another kind is kept under a second name`()
        async throws
    {
        account.set("text", forKey: Self.name)
        let store = SettingsStore(device: device, account: account)
        let reports = try await SettingsLog.reports { try store.change { try $0.setGoal() } }
        #expect(reports.contains("What was not readable is kept under a second name."))
        #expect(!reports.contains { $0.contains("text") })
        #expect(SettingsDocument(in: account).onSiteGoal?.percent == 60)
        #expect(account.object(forKey: Self.secondName) as? String == "text")
    }

    @Test
    func `an exchange without a choice leaves damaged settings where they are`() throws {
        account.set(Self.damaged, forKey: Self.name)
        try SettingsStore(device: device, account: account).exchange()
        #expect(account.object(forKey: Self.name) as? Data == Self.damaged)
        #expect(account.writes == 1)
    }

    @Test
    func `the account repairs a device whose settings are damaged`() throws {
        let store = SettingsStore(device: FakeStorage(), account: account)
        try store.change { try $0.setGoal() }
        device.set(Self.damaged, forKey: Self.name)
        let repaired = SettingsStore(device: device, account: account)
        try repaired.exchange()
        #expect(repaired.document == store.document)
    }

    @Test
    func `the widget reads without a change to the places`() {
        device.set(Self.damaged, forKey: Self.name)
        let writes = device.writes
        #expect(SettingsDocument(device: device, account: account) == SettingsDocument())
        #expect(device.writes == writes)
        #expect(account.writes == 0)
    }

    @Test
    func `only unreadable settings are reported, without what they hold`() async throws {
        let readable = try SettingsDocument().stored()
        let reports = try await SettingsLog.reports {
            for value in [nil, readable, "invented text"] as [Any?] {
                device.set(value, forKey: Self.name)
                #expect(SettingsDocument(in: device) == SettingsDocument())
            }
        }
        #expect(!reports.contains { $0.contains("text") })
        #expect(reports.count { $0 == "The stored settings are not readable." } == 1)
    }
}
