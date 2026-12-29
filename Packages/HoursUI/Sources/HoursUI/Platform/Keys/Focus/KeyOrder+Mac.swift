#if os(macOS)
    import AppKit
    import OSLog

    /// Tells after each Tab key what comes next for the system.
    @MainActor
    enum KeyOrder {
        private static let tab = 48
        private static let wait = 0.25
        private static let most = 40
        private static let letters = 28

        static func watch() {
            NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
                if Int(event.keyCode) == tab {
                    tell("before the key", isWhole: false)
                    Task {
                        try? await Task.sleep(for: .seconds(wait))
                        tell("after the key", isWhole: true)
                    }
                }
                return event
            }
        }

        private static func tell(_ when: String, isWhole: Bool) {
            guard let window = NSApplication.shared.keyWindow else { return }
            let holder = window.firstResponder as? NSView
            say("\(when): \(name(holder)), next \(name(holder?.nextValidKeyView))")
            guard isWhole, let content = window.contentView else { return }
            var next: NSView? = content
            var seen: [NSView] = []
            while let view = next, !seen.contains(view), seen.count < most {
                seen.append(view)
                next = view.nextKeyView
            }
            say("chain: \(seen.map(name).joined(separator: " > "))")
            list(content, depth: 0)
        }

        private static func list(_ view: NSView, depth: Int) {
            if view is NSScrollView || view.canBecomeKeyView || view.acceptsFirstResponder {
                say("tree \(depth): \(name(view)) key \(view.canBecomeKeyView)")
            }
            for child in view.subviews { list(child, depth: depth + 1) }
        }

        private static func name(_ view: NSView?) -> String {
            guard let view else { return "nothing" }
            let box = view.convert(view.bounds, to: nil)
            let kind = String(describing: type(of: view)).prefix(letters)
            return "\(kind)(\(Int(box.minX)) \(Int(box.minY)) \(Int(box.width)) \(Int(box.height)))"
        }

        private static func say(_ words: String) {
            Logger(subsystem: "focus", category: "chain").notice("\(words, privacy: .public)")
        }
    }
#endif
