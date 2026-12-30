import Foundation
import HoursCore
import Testing

@testable import HoursDevice

@MainActor
@Suite("Settings on several devices", .timeLimit(.minutes(1)))
struct SeveralDevicesTests {
    private let phone = FakeStorage()
    private let computer = FakeStorage()
    private let onPhone: SettingsStore
    private let onComputer: SettingsStore

    init() {
        onPhone = SettingsStore(device: FakeStorage(), account: phone)
        onComputer = SettingsStore(device: FakeStorage(), account: computer)
    }

    @Test
    func `both changes survive when one device replaces the copy of the other`() throws {
        try onPhone.change { try $0.setTarget(.seconds(115_200), from: .april2027, at: .now) }
        try onComputer.change { try $0.setGoal() }

        computer.replace(phone)
        try onPhone.exchange()
        phone.replace(computer)
        try onComputer.exchange()

        #expect(onPhone.document == onComputer.document)
        #expect(onPhone.document.onSiteGoal?.percent == 60)
        #expect(
            onPhone.document.weeklyTargets.byStartMonth == [.april2027: .seconds(115_200)]
        )
    }

    @Test
    func `[SR-076b2c2da5c4/AK-jgjp] a calendar is left out on the other device too`() throws {
        try onPhone.change { $0.leaveOutGarden() }
        try onComputer.change { try $0.setGoal() }
        phone.replace(computer)
        try onComputer.exchange()
        #expect(onComputer.document.leavesOutGarden)
        #expect(onComputer.document.onSiteGoal?.percent == 60)
    }

    @Test
    func `what arrives while a change is made is not replaced`() throws {
        try onPhone.change { try $0.setTarget(.seconds(115_200), from: .april2027, at: .now) }
        try onComputer.change { settings in
            phone.replace(computer)
            try settings.setGoal()
        }
        #expect(SettingsDocument(in: computer) == onComputer.document)
        #expect(
            onComputer.document.weeklyTargets.byStartMonth == [.april2027: .seconds(115_200)]
        )
    }

    @Test
    func `what the account has lost is sent again`() throws {
        try onPhone.change { try $0.setTarget(.seconds(115_200), from: .april2027, at: .now) }
        FakeStorage().replace(phone)
        try onPhone.exchange()
        #expect(SettingsDocument(in: phone) == onPhone.document)
    }

    @Test
    func `the exchange ends when both devices have the same`() throws {
        try onPhone.change { try $0.setTarget(.seconds(115_200), from: .april2027, at: .now) }
        let later = Date.now + 1
        try onComputer.change { try $0.setTarget(.seconds(108_000), from: .april2027, at: later) }
        for _ in 1...3 {
            computer.replace(phone)
            try onPhone.exchange()
            phone.replace(computer)
            try onComputer.exchange()
        }
        #expect(onPhone.document == onComputer.document)
        #expect(onPhone.document.weeklyTargets.byStartMonth == [.april2027: .seconds(108_000)])
        #expect(phone.writes + computer.writes <= 3)
    }

    @Test
    func `a change is later than all that has arrived, even from a clock that is ahead`() throws {
        let ahead = Date.now + 120
        try onComputer.change { try $0.setTarget(.seconds(108_000), from: .april2027, at: ahead) }
        computer.replace(phone)
        try onPhone.change { try $0.setTarget(.seconds(115_200), from: .april2027, at: .now) }
        #expect(onPhone.document.weeklyTargets.byStartMonth == [.april2027: .seconds(115_200)])
    }

    @Test
    func `the widget uses what has arrived while the app was closed, and writes nothing`() throws {
        let device = FakeStorage()
        let closed = SettingsStore(device: device, account: FakeStorage())
        try closed.change { settings in
            try settings.setTarget(.seconds(144_000), from: .april2027, at: .now)
            try settings.setGoal()
        }
        let later = Date.now + 1
        try onPhone.change { try $0.setTarget(.seconds(115_200), from: .april2027, at: later) }
        phone.replace(computer)

        let settings = SettingsDocument(device: device, account: computer)
        #expect(settings.onSiteGoal?.percent == 60)
        #expect(settings.weeklyTargets.byStartMonth == [.april2027: .seconds(115_200)])
        #expect(device.writes == 1)
        #expect(computer.writes == 0)
    }

    @Test
    func `another way to write the same letters is no reason to send`() throws {
        let title = "Buero\u{308}"
        for (store, text) in [
            (onPhone, title.precomposedStringWithCanonicalMapping),
            (onComputer, title.decomposedStringWithCanonicalMapping),
        ] {
            let time = Date(timeIntervalSinceReferenceDate: 0)
            try store.change { settings in
                settings.select(EventTitle(text), in: .sickness, isSelected: true, at: time)
            }
        }
        #expect(try onPhone.document.stored() != onComputer.document.stored())
        computer.replace(phone)
        try onPhone.exchange()
        #expect(phone.writes == 1)
    }

    @Test
    func `whatever arrives while the app runs is taken over`() async throws {
        let following = Task { try await onComputer.follow() }
        defer { following.cancel() }
        for hours in [30, 32] {
            let target = Duration.seconds(hours * 3_600)
            try onPhone.change { try $0.setTarget(target, from: .april2027, at: .now) }
            phone.replace(computer)
            for await document in Observations({ onComputer.document })
            where document.weeklyTargets.byStartMonth == [.april2027: target] {
                break
            }
            #expect(onComputer.document == onPhone.document)
        }
    }

    @Test
    func `[SR-076b2c2da5c4/AK-dm7b] what waited for a connection arrives with it`() throws {
        try onPhone.change { try $0.setTarget(.seconds(115_200), from: .april2027, at: .now) }
        try onComputer.exchange()
        #expect(onComputer.document.weeklyTargets.byStartMonth.isEmpty)
        phone.replace(computer)
        try onComputer.exchange()
        #expect(
            onComputer.document.weeklyTargets.byStartMonth == [.april2027: .seconds(115_200)]
        )
    }
}
