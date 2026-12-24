import Foundation
import Synchronization
import Testing

@testable import HoursDevice

@Suite("Signals of notifications", .timeLimit(.minutes(1)))
struct SignalsTests {
    private static let name = Notification.Name("invented")

    private let center = NotificationCenter()

    /// A gap between the first value and the start of listening shows only now and then.
    @Test
    func `nothing is lost right after the first value`() async throws {
        for _ in 1...200 {
            var signals = center.signals(of: Self.name).makeAsyncIterator()
            try #require(await signals.next() != nil)
            center.post(name: Self.name, object: nil)
            try #require(await signals.next() != nil)
        }
    }

    @Test
    func `nothing is lost while the receiver is busy`() async throws {
        var signals = center.signals(of: Self.name).makeAsyncIterator()
        try #require(await signals.next() != nil)
        center.post(name: Self.name, object: nil)
        // Without a place to wait in, the signal would be gone by now.
        try await Task.sleep(for: .milliseconds(200))
        #expect(await signals.next() != nil)
    }

    @Test
    func `nobody listens after the receiver has ended`() async throws {
        let heard = Mutex(0)
        let signals = center.signals(of: Self.name) { _ in
            heard.withLock { $0 += 1 }
            return true
        }
        let (values, arrived) = AsyncStream.makeStream(of: Void.self)
        let receiver = Task {
            for await _ in signals { arrived.yield() }
        }
        var arrivals = values.makeAsyncIterator()
        try #require(await arrivals.next() != nil)
        receiver.cancel()
        await receiver.value
        center.post(name: Self.name, object: nil)
        // Whoever still listened would hear of it only a little later.
        try await Task.sleep(for: .milliseconds(200))
        #expect(heard.withLock { $0 } == 0)
    }
}
