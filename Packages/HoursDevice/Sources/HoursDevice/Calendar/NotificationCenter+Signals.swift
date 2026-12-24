import Foundation

extension NotificationCenter {
    /// Returns a stream with a value at its start and one for each notification with a name.
    ///
    /// The first value comes when the stream already listens. Notifications that arrive while the
    /// receiver is busy lead to one value.
    func signals(of name: Notification.Name) -> AsyncStream<Void> {
        signals(of: name) { _ in true }
    }

    /// Returns such a stream without the notifications that do not count.
    func signals(
        of name: Notification.Name,
        where counts: @escaping @Sendable (Notification) -> Bool,
    ) -> AsyncStream<Void> {
        let (stream, continuation) = AsyncStream.makeStream(
            of: Void.self,
            bufferingPolicy: .bufferingNewest(1),
        )
        let listener = Task {
            var notifications = notifications(named: name).filter(counts).makeAsyncIterator()
            continuation.yield()
            while await notifications.next() != nil {
                continuation.yield()
            }
        }
        continuation.onTermination = { _ in listener.cancel() }
        return stream
    }
}
