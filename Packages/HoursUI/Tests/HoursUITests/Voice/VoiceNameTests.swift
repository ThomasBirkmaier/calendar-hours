import HoursCore
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("Where VoiceOver goes on", .timeLimit(.minutes(1)))
struct VoiceNameTests {
    @Test
    func `from days on site that are gone it goes to the hours of the same period`() async throws {
        let test = try TestSession()
        await test.follow()
        test.finish(.tap(.attendance(.month)))
        let names = test.stops().map(\.id)
        #expect(names.allSatisfy { $0.next(in: names) == nil })
        try await test.countDaysOnSite(false)
        let left = test.stops().map(\.id)
        var gone: [VoiceName] = []
        for name in names {
            if case .onSite(let unit) = name.subject {
                gone.append(name)
                #expect(!left.contains(name) && name.next(in: left)?.subject == .hours(unit))
            } else {
                #expect(name.next(in: left) == nil)
            }
        }
        // The rates of the week, the month and the year, and the split of the one that is open.
        #expect(gone.count > 3)
    }
}
