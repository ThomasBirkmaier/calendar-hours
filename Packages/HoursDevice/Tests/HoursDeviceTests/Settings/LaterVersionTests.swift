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

    private let device = FakeStorage()
    private let account = FakeStorage()
    private let store: SettingsStore

    init() throws {
        account.set(Data(#"{"choices":[\#(Self.foreign)]}"#.utf8), forKey: Self.name)
        store = SettingsStore(device: device, account: account)
        try store.exchange()
    }

    @Test
    func `a change leaves them as they are`() throws {
        try store.change { try $0.setTarget(.seconds(115_200), from: .april2027, at: .now) }
        for place in [device, account] {
            let stored = try #require(place.object(forKey: Self.name) as? Data)
            #expect(stored.firstRange(of: Data(Self.foreign.utf8)) != nil)
            #expect(try SettingsDocument(stored: stored).weeklyTargets.byStartMonth.count == 1)
        }
    }
}
