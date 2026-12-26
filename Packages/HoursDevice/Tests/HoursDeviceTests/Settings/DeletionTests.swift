import Foundation
import HoursCore
import Testing

@testable import HoursDevice

@MainActor
@Suite("Delete all settings on this device and on the others")
struct DeletionTests {
    private static let name = "settings"
    private static let deletedName = "settings-deleted"
    private static let unreadableName = "settings-unreadable"
    private static let office = CalendarDescription(title: "Office", account: "Home")

    private let device = FakeStorage()
    private let account = FakeStorage()
    private let otherDevice = FakeStorage()
    private let otherAccount = FakeStorage()
    private let store: SettingsStore
    private let other: SettingsStore

    /// “Office” is a work calendar on both devices.
    init() throws {
        store = SettingsStore(device: device, account: account)
        other = SettingsStore(device: otherDevice, account: otherAccount)
        try store.change { $0.assign(.work, to: Self.office, at: .now) }
        account.replace(otherAccount)
        try other.exchange()
    }

    private func deleteAll() throws {
        try store.change { $0.deleteAll(at: .now) }
    }

    @Test
    func `[SR-e78ff9773c85/AK-r2nc] no name is left in any place, also not of the past`() throws {
        try store.change { $0.assign(nil, to: Self.office, at: .now) }
        #expect(device.contains("Office"))
        #expect(account.contains("Home"))
        try deleteAll()
        for place in [device, account] {
            #expect(!place.contains("Office"))
            #expect(!place.contains("Home"))
            #expect(place.object(forKey: Self.deletedName) as? Int == store.document.deleted)
        }
    }

    @Test
    func `[SR-e78ff9773c85/AK-vcx2] settings that were not readable go as well`() throws {
        let damaged = Data("{Office".utf8)
        device.set(damaged, forKey: Self.name)
        account.set("Office", forKey: Self.name)
        try store.change { try $0.setGoal() }
        #expect(device.object(forKey: Self.unreadableName) as? Data == damaged)
        // These are not kept under the second name yet.
        device.set(damaged, forKey: Self.name)
        try deleteAll()
        for place in [device, account] {
            #expect(place.object(forKey: Self.unreadableName) == nil)
            #expect(!place.contains("Office"))
        }
    }

    @Test
    func `what another device has kept as not readable goes when the deletion arrives`() throws {
        let damaged = Data("{Office".utf8)
        // Without a connection, both places of this device keep it under the second name.
        for place in [otherDevice, otherAccount] { place.set(damaged, forKey: Self.name) }
        try other.change { try $0.setGoal() }
        #expect(otherAccount.object(forKey: Self.unreadableName) as? Data == damaged)
        try deleteAll()
        account.replace(otherAccount, only: Self.deletedName)
        account.replace(otherAccount, only: Self.name)
        try other.exchange()
        for place in [otherDevice, otherAccount] {
            #expect(!place.contains("Office"))
            #expect(place.object(forKey: Self.unreadableName) == nil)
        }
    }

    @Test(arguments: [true, false])
    func `what is not readable does not stay beside the time of a deletion`(isHere: Bool) throws {
        let place = isHere ? device : account
        let damaged = Data("{Office".utf8)
        try deleteAll()
        place.set(damaged, forKey: Self.name)
        try store.exchange()
        #expect(!place.contains("Office"))
        #expect(SettingsDocument(in: place) == store.document)
        // The next change does not keep it under the second name either.
        place.set(damaged, forKey: Self.name)
        try store.change { try $0.setGoal() }
        #expect(!place.contains("Office"))
        let writes = device.writes + account.writes
        try store.exchange()
        #expect(device.writes + account.writes == writes)
    }

    @Test
    func `the time of a deletion is written once, before anything else`() throws {
        var times: [Int?] = []
        for place in [device, account] {
            place.afterWrite = { times.append(place.object(forKey: Self.deletedName) as? Int) }
        }
        try deleteAll()
        // Each place gets the time and the settings.
        #expect(times == Array(repeating: store.document.deleted, count: 4))
        try store.change { try $0.setGoal() }
        #expect(times.count == 6)
    }

    @Test
    func `a deletion survives a restart, also without readable settings`() throws {
        try deleteAll()
        for value in [device.object(forKey: Self.name), nil, "text"] as [Any?] {
            device.set(value, forKey: Self.name)
            let started = SettingsStore(device: device, account: FakeStorage(isClosed: true))
            #expect(started.document == store.document)
            #expect(started.document.deleted != nil)
        }
    }

    @Test
    func `[SR-6f1a4c75d110/AK-rs4v] the app deletes when it is opened after the arrival`() throws {
        try deleteAll()
        account.replace(otherAccount)
        let opened = SettingsStore(device: otherDevice, account: otherAccount)
        try opened.exchange()
        #expect(opened.document.isEmpty)
        #expect(!otherDevice.contains("Office"))
        #expect(otherAccount.writes == 0)
    }

    @Test(arguments: [true, false])
    func `[SR-6f1a4c75d110/AK-vq95] a device that was offline brings nothing back`(
        wins: Bool
    ) throws {
        try other.change { try $0.setGoal() }
        // The app is gone from this device as soon as the account has the time.
        try deleteAll()
        if wins {
            account.replace(otherAccount, only: Self.deletedName)
        } else {
            account.replace(otherAccount)
        }
        try other.exchange()
        #expect(other.document.isEmpty)
        for place in [otherDevice, otherAccount] {
            #expect(!place.contains("Office"))
            #expect(SettingsDocument(in: place) == other.document)
        }
    }

    @Test
    func `[SR-6f1a4c75d110/AK-tn40] a later setting of another device stays alone`() throws {
        try deleteAll()
        let later = Date.now + 1
        try other.change { try $0.setTarget(.seconds(115_200), from: .april2027, at: later) }
        otherAccount.replace(account)
        try store.exchange()
        account.replace(otherAccount)
        try other.exchange()
        #expect(store.document == other.document)
        #expect(store.document.weeklyTargets.byStartMonth == [.april2027: .seconds(115_200)])
        #expect(store.document.decidedCalendars.isEmpty)
    }

    @Test
    func `[SR-6f1a4c75d110/AK-kjsz] a setting counts although the clock is behind`() throws {
        try deleteAll()
        account.replace(otherAccount)
        let behind = Date.now - 7_200
        try other.change { $0.assign(.work, to: Self.office, at: behind) }
        otherAccount.replace(account)
        try store.exchange()
        for settings in [store.document, other.document] {
            #expect(settings.assignedCalendars == [Self.office: .work])
        }
    }

    @Test
    func `a deletion on a new device ends what the account brings later`() throws {
        let (place, copy) = (FakeStorage(), FakeStorage())
        let new = SettingsStore(device: place, account: copy)
        try new.change { $0.deleteAll(at: .now) }
        account.replace(copy)
        try new.exchange()
        #expect(new.document.isEmpty)
        copy.replace(account)
        try store.exchange()
        for storage in [place, copy, device, account] {
            #expect(!storage.contains("Office"))
        }
    }

    @Test
    func `older settings beside the time are written anew once, and never shown`() throws {
        try deleteAll()
        otherDevice.replace(device, only: Self.name)
        otherAccount.replace(account, only: Self.name)
        let started = SettingsStore(device: device, account: account)
        #expect(started.document.isEmpty)
        #expect(device.contains("Office"))
        try started.exchange()
        for place in [device, account] {
            #expect(!place.contains("Office"))
        }
        let writes = device.writes + account.writes
        try started.exchange()
        #expect(device.writes + account.writes == writes)
    }

    @Test
    func `the widget uses no setting that a deletion in the account has ended`() throws {
        try deleteAll()
        account.replace(otherAccount)
        let writes = otherDevice.writes
        #expect(SettingsDocument(device: otherDevice, account: otherAccount).isEmpty)
        #expect(otherDevice.writes == writes)
        #expect(otherDevice.contains("Office"))
    }
}
