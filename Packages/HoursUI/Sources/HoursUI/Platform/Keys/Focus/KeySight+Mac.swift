#if os(macOS)
    import AppKit
    import Observation

    /// Notes whether the person goes by keys, so that they want to see where the focus is, or by
    /// the pointer.
    @MainActor
    @Observable
    final class KeySight {
        /// The keys that say nothing of it, because they do something wherever the focus is.
        private static let commands: NSEvent.ModifierFlags = .command

        /// Whether the last thing pressed was a key.
        private(set) var isByKeys = false
        @ObservationIgnored
        private var monitor: Any?

        /// Looks at every key and click of the app from now on, and leaves them as they are.
        func watch() {
            end()
            let kinds: NSEvent.EventTypeMask = [.keyDown, .leftMouseDown, .rightMouseDown]
            monitor = NSEvent.addLocalMonitorForEvents(matching: kinds) { [weak self] event in
                self?.note(event)
                return event
            }
        }

        /// Looks at nothing any more.
        func end() {
            if let monitor { NSEvent.removeMonitor(monitor) }
            monitor = nil
        }

        /// Notes a key or a click.
        func note(_ event: NSEvent) {
            if event.type != .keyDown {
                isByKeys = false
            } else if event.modifierFlags.isDisjoint(with: Self.commands) {
                isByKeys = true
            }
        }

        isolated deinit {
            end()
        }
    }
#endif
