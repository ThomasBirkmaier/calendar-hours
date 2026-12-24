import Foundation
import HoursCore
import HoursDevice
import Testing

@MainActor
@Suite("Settings of a later version of the app")
struct LaterVersionTests {
    private static let name = "settings"
    /// A setting that this version cannot read.
    private static let foreign =
        #"{"choice":{"changed":1000,"value":"blue"},"key":{"kind":"color","names":[]}}"#

    private let phone = FakeStorage()
    private let mac = FakeStorage()
    private let account = FakeStorage()
    private let onPhone: SettingsStore

    /// A later version on the Mac has stored the setting, and it has reached the iPhone.
    init() throws {
        let settings = Data(#"{"choices":[\#(Self.foreign)]}"#.utf8)
        mac.set(settings, forKey: Self.name)
        account.set(settings, forKey: Self.name)
        onPhone = SettingsStore(device: phone, account: account)
        try onPhone.exchange()
    }

    @Test
    func `[SR-44d688ae7def/AK-dj72] a change on the iPhone leaves them as they are`() throws {
        try onPhone.change { try $0.setTarget(.seconds(115_200), from: .april2027, at: .now) }
        try SettingsStore(device: mac, account: account).exchange()
        for place in [phone, account, mac] {
            let stored = try #require(place.object(forKey: Self.name) as? Data)
            #expect(stored.firstRange(of: Data(Self.foreign.utf8)) != nil)
            #expect(try SettingsDocument(stored: stored).weeklyTargets.byStartMonth.count == 1)
        }
    }

    @Test
    func `[SR-cd6dacd5b31c/AK-ztmt] the iPhone tells that it needs an update`() async {
        let now = Date.now
        let reading = await HoursReader(FakeSource())
            .read(Period.week.days, settings: onPhone.document, timeZone: .current, at: now)
        #expect(reading.needsUpdate)
    }
}
