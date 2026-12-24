import Foundation
import Testing

@testable import HoursDevice

@Suite("The settings in the Apple Account", .serialized, .timeLimit(.minutes(1)))
struct AccountStorageTests {
    private static let noRoom = "The account has no room for the settings."

    private let account = NSUbiquitousKeyValueStore.default

    /// Reports a change the way the system does.
    private func report(_ reason: Int?) {
        NotificationCenter.default.post(
            name: NSUbiquitousKeyValueStore.didChangeExternallyNotification,
            object: account,
            userInfo: reason.map { [NSUbiquitousKeyValueStoreChangeReasonKey: $0] },
        )
    }

    @Test(arguments: [
        NSUbiquitousKeyValueStoreServerChange,
        NSUbiquitousKeyValueStoreInitialSyncChange,
        NSUbiquitousKeyValueStoreAccountChange,
        nil,
    ])
    func `a report that settings may have arrived is passed on`(reason: Int?) async throws {
        let reports = try await SettingsLog.reports {
            var changes = account.changes().makeAsyncIterator()
            #expect(await changes.next() != nil)
            report(reason)
            #expect(await changes.next() != nil)
        }
        #expect(!reports.contains(Self.noRoom))
    }

    @Test
    func `settings still arrive after the account was full`() async {
        var changes = account.changes().makeAsyncIterator()
        #expect(await changes.next() != nil)
        report(NSUbiquitousKeyValueStoreQuotaViolationChange)
        report(NSUbiquitousKeyValueStoreServerChange)
        #expect(await changes.next() != nil)
    }

    @Test
    func `a report that the account is full leads to nothing but an error`() async throws {
        let reports = try await SettingsLog.reports {
            let changes = account.changes()
            var current = changes.makeAsyncIterator()
            #expect(await current.next() != nil)
            report(NSUbiquitousKeyValueStoreQuotaViolationChange)
            let next = Task {
                var following = changes.makeAsyncIterator()
                return await following.next()
            }
            try await Task.sleep(for: .milliseconds(200))
            next.cancel()
            #expect(await next.value == nil)
        }
        #expect(reports.contains(Self.noRoom))
    }
}
