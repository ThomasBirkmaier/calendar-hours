import Foundation
import HoursCore
import Testing

@testable import HoursDevice

@MainActor
@Suite("Keep the settings")
struct SettingsStoreTests {
    /// When somebody hears of a change that is still being made.
    enum Moment: CaseIterable {
        case deviceHasKept
        case accountIsAboutToKeep
        case documentChanges
    }

    private let device = FakeStorage()
    private let account = FakeStorage()

    private let store: SettingsStore

    init() {
        store = SettingsStore(device: device, account: account)
    }

    @Test
    func `[SR-bd410cb69cdb/AK-krzc] without an account a goal survives a restart`() throws {
        let none = FakeStorage(isClosed: true)
        try SettingsStore(device: device, account: none).change { try $0.setGoal() }
        let started = SettingsStore(device: device, account: none)
        try started.exchange()
        #expect(started.document.onSiteGoal?.percent == 60)
    }

    @Test
    func `the first start asks for the settings of the other devices and sends nothing`() throws {
        try store.exchange()
        #expect(store.document == SettingsDocument())
        #expect(account.writes == 0)
        #expect(account.synchronizations == 1)
    }

    @Test
    func `[SR-076b2c2da5c4/AK-cw6q] a change is on the device and in the account at once`() throws {
        try store.change { try $0.setTarget(.seconds(115_200), from: .april2027, at: .now) }
        for place in [device, account] {
            let targets = SettingsDocument(in: place).weeklyTargets
            #expect(targets.byStartMonth == [.april2027: .seconds(115_200)])
        }
    }

    @Test
    func `a change that fails leaves the settings as they are`() throws {
        #expect(throws: WeeklyTargetError.self) {
            try store.change { settings in
                try settings.setGoal()
                try settings.setTarget(.seconds(1), from: .january2027, at: .now)
            }
        }
        #expect(store.document == SettingsDocument())
        #expect(device.writes == 0)
    }

    @Test
    func `a change that is made inside another one survives`() throws {
        try store.change { settings in
            try settings.setTarget(.seconds(115_200), from: .april2027, at: .now)
            try store.change { try $0.setGoal() }
        }
        for settings in [
            store.document,
            SettingsDocument(in: device),
            SettingsDocument(in: account),
        ] {
            #expect(settings.weeklyTargets.byStartMonth == [.april2027: .seconds(115_200)])
            #expect(settings.onSiteGoal?.percent == 60)
        }
    }

    @Test(arguments: Moment.allCases)
    func `a change that somebody makes on hearing of another one survives`(moment: Moment) throws {
        let react: @Sendable () -> Void = {
            MainActor.assumeIsolated {
                // Its own change must not make it react again.
                guard SettingsDocument(in: device).weeklyTargets.byStartMonth.isEmpty else {
                    return
                }
                _ = #expect(throws: Never.self) {
                    try store.change { settings in
                        try settings.setTarget(.seconds(115_200), from: .april2027, at: .now)
                    }
                }
            }
        }
        switch moment {
        case .deviceHasKept: device.afterWrite = react
        case .accountIsAboutToKeep: account.beforeWrite = react
        case .documentChanges:
            withObservationTracking({ _ = store.document }, onChange: react)
        }
        try store.change { try $0.setGoal() }
        for settings in [
            store.document,
            SettingsDocument(in: device),
            SettingsDocument(in: account),
        ] {
            #expect(settings.weeklyTargets.byStartMonth == [.april2027: .seconds(115_200)])
            #expect(settings.onSiteGoal?.percent == 60)
        }
    }

    @Test
    func `settings that the device gives later than at the start survive`() throws {
        try store.change { try $0.setGoal() }
        device.isClosed = true
        let early = SettingsStore(device: device, account: FakeStorage(isClosed: true))
        #expect(early.document == SettingsDocument())
        device.isClosed = false
        try early.exchange()
        #expect(early.document == store.document)
        #expect(SettingsDocument(in: device) == store.document)
    }

    @Test
    func `nothing is sent that is there already`() throws {
        try store.change { try $0.setGoal() }
        try store.exchange()
        try store.exchange()
        #expect(account.writes == 1)
    }

    @Test
    func `a new device takes over what the account holds`() throws {
        try store.change { try $0.setGoal() }
        let other = FakeStorage()
        let started = SettingsStore(device: other, account: account)
        try started.exchange()
        #expect(started.document.onSiteGoal?.percent == 60)
        #expect(SettingsDocument(in: other) == started.document)
    }

    @Test
    func `[SR-076b2c2da5c4/AK-rjp4] a start takes over what arrived before it`() throws {
        let other = FakeStorage()
        try SettingsStore(device: other, account: FakeStorage())
            .change { settings in
                try settings.setTarget(.seconds(144_000), from: .january2027, at: .now)
            }
        try store.change { try $0.setTarget(.seconds(115_200), from: .april2027, at: .now) }
        let started = SettingsStore(device: other, account: account)
        try started.exchange()
        #expect(
            started.document.weeklyTargets.byStartMonth
                == [.january2027: .seconds(144_000), .april2027: .seconds(115_200)]
        )
    }
}
