#if os(macOS)
    import OSLog
    import SwiftUI

    /// Leads the Tab key from stop to stop inside a view.
    struct TabOrder: ViewModifier {
        @Environment(\.contentStop)
        private var focus
        @State
        private var stops: [ContentStop] = []

        func body(content: Content) -> some View {
            content
                .onPreferenceChange(TabStops.self) { next in
                    MainActor.assumeIsolated {
                        stops = next
                        tell("\(next.count) stops: \(next)")
                    }
                }
                .onKeyPress(keys: [.tab], phases: [.down, .repeat]) { press in
                    tell(
                        "tab with \(press.modifiers) at \(String(describing: focus?.wrappedValue))"
                    )
                    guard let focus, let now = focus.wrappedValue,
                        let place = stops.firstIndex(of: now)
                    else { return .ignored }
                    let next = place + (press.modifiers.contains(.shift) ? -1 : 1)
                    guard stops.indices.contains(next) else { return .ignored }
                    focus.wrappedValue = stops[next]
                    return .handled
                }
        }

        private func tell(_ words: String) {
            Logger(subsystem: "focus", category: "order").notice("\(words, privacy: .public)")
        }
    }
#endif
