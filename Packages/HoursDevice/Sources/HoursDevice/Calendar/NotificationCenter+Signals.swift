import Foundation

extension NotificationCenter {
    /// Returns a stream with a value at its start and one for each notification with a name.
    ///
    /// The first value comes when the stream already listens. Notifications that arrive while the
    /// receiver is busy lead to one value.
    func signals(of name: Notification.Name) -> AsyncStream<Void> {
        let (stream, continuation) = AsyncStream.makeStream(
            of: Void.self,
            bufferingPolicy: .bufferingNewest(1),
        )
        let listener = Task {
            let notifications = notifications(named: name).makeAsyncIterator()
            continuation.yield()
            while await notifications.next() != nil {
                continuation.yield()
            }
        }
        continuation.onTermination = { _ in listener.cancel() }
        return stream
    }
}
