import Foundation
import HoursCore
import Testing

/// Histories of three devices that are offline most of the time and whose clocks differ.
@Suite("A deletion of all settings reaches every device")
struct DeletionHistoryTests {
    private static let histories: UInt64 = 400
    private static let steps = 100...140
    /// Enough exchanges for everything to come to every device.
    private static let rounds = 8
    private static let office = CalendarDescription(title: "Office", account: "Home")
    private static let months = [Month.january2027, .february2027, .march2027, .april2027]

    private var account = CloudAccount()

    /// Sets a weekly target of 32 hours from April 2027, which has to be allowed.
    private static func setTarget(_ settings: inout SettingsDocument, at time: Date) {
        #expect(throws: Never.self) {
            try settings.setTarget(.hours(32), from: .april2027, at: time)
        }
    }

    /// Changes or removes one of a few weekly targets, or deletes all settings.
    private static func change(
        _ settings: inout SettingsDocument,
        at time: Date,
        _ dice: inout Dice,
    ) {
        let month = months[.random(in: 0..<months.count, using: &dice)]
        switch Int.random(in: 0...9, using: &dice) {
        case 0, 1: settings.deleteAll(at: time)
        case 2...4: settings.removeTarget(from: month, at: time)
        case let number: try? settings.setTarget(.hours(number), from: month, at: time)
        }
    }

    /// Lets every device exchange everything until nothing new can come any more.
    private mutating func settle(_ devices: inout [CarriedDevice], _ dice: inout Dice) {
        for _ in 1...Self.rounds {
            for index in devices.indices {
                devices[index].exchange(with: &account) { Bool.random(using: &dice) }
            }
        }
    }

    /// Returns whether the account and all places of the devices hold exactly some settings.
    private func holds(_ settings: SettingsDocument, on devices: [CarriedDevice]) -> Bool {
        ([account.values] + devices.flatMap { [$0.storage, $0.copy] })
            .allSatisfy { $0.document == settings }
            && devices.allSatisfy { $0.document == settings }
    }

    @Test
    mutating func `any history ends with the same settings in every place, and in silence`() {
        for seed in 1...Self.histories {
            var dice = Dice(seed: seed)
            // In whatever order everything arrives, it ends like this.
            var expected = SettingsDocument()
            account = CloudAccount()
            var devices = (1...3)
                .map { _ in CarriedDevice(clockError: .random(in: -50...50, using: &dice)) }
            for time in Self.steps {
                let index = Int.random(in: 0...2, using: &dice)
                if Bool.random(using: &dice) {
                    devices[index].change(at: time) { Self.change(&$0, at: $1, &dice) }
                    expected = expected.merged(with: devices[index].document)
                } else {
                    // Both values travel alone, in any order.
                    let names = StoredValues.Name.allCases.shuffled(using: &dice)
                        .prefix(.random(in: 1...2, using: &dice))
                    devices[index]
                        .exchange(with: &account, Array(names)) {
                            Bool.random(using: &dice)
                        }
                }
            }
            settle(&devices, &dice)
            #expect(holds(expected, on: devices), "history \(seed)")

            let writes = devices.map(\.writes)
            settle(&devices, &dice)
            #expect(devices.map(\.writes) == writes, "history \(seed)")
        }
    }

    @Test(arguments: [true, false])
    mutating func `[SR-6f1a4c75d110/AK-vq95] a Mac that was offline brings nothing back`(
        wins: Bool
    ) {
        var (phone, mac) = (CarriedDevice(), CarriedDevice())
        phone.change(at: 10) { Self.setTarget(&$0, at: $1) }
        phone.exchange(with: &account) { true }
        mac.exchange(with: &account) { true }
        mac.change(at: 20) { $0.removeTarget(from: .january2027, at: $1) }
        phone.change(at: 50) { $0.deleteAll(at: $1) }
        // From now on the iPhone is without the app.
        phone.exchange(with: &account) { true }

        mac.exchange(with: &account) { wins }
        mac.exchange(with: &account) { true }
        #expect(mac.document.isEmpty)
        #expect(holds(mac.document, on: [mac]))
    }

    @Test
    mutating func `a deletion on a new device ends what iCloud brings later`() {
        var (phone, new) = (CarriedDevice(), CarriedDevice())
        phone.change(at: 10) { Self.setTarget(&$0, at: $1) }
        phone.exchange(with: &account) { true }
        new.change(at: 90) { $0.deleteAll(at: $1) }
        for _ in 1...2 {
            new.exchange(with: &account) { false }
            phone.exchange(with: &account) { false }
        }
        #expect(phone.document.isEmpty)
        #expect(holds(phone.document, on: [phone, new]))
    }

    @Test
    mutating func `[SR-6f1a4c75d110/AK-tn40] a choice after the deletion stays alone`() {
        var (phone, mac) = (CarriedDevice(), CarriedDevice())
        phone.change(at: 10) { $0.assign(.work, to: Self.office, at: $1) }
        phone.exchange(with: &account) { true }
        mac.exchange(with: &account) { true }
        phone.change(at: 50) { $0.deleteAll(at: $1) }
        mac.change(at: 60) { Self.setTarget(&$0, at: $1) }
        for _ in 1...2 {
            phone.exchange(with: &account) { true }
            mac.exchange(with: &account) { true }
        }
        #expect(mac.document.weeklyTargets.byStartMonth == [.april2027: .hours(32)])
        #expect(mac.document.decidedCalendars.isEmpty)
        #expect(holds(mac.document, on: [phone, mac]))
    }

    @Test
    mutating func `[SR-6f1a4c75d110/AK-kjsz] a choice counts although the clock is behind`() {
        var (phone, mac) = (CarriedDevice(), CarriedDevice(clockError: -7_200_000))
        phone.change(at: 50) { $0.deleteAll(at: $1) }
        phone.exchange(with: &account) { true }
        mac.exchange(with: &account) { true }
        mac.change(at: 60) { $0.assign(.work, to: Self.office, at: $1) }
        mac.exchange(with: &account) { true }
        phone.exchange(with: &account) { true }
        #expect(phone.document.assignedCalendars == [Self.office: .work])
        #expect(holds(phone.document, on: [phone, mac]))
    }
}
