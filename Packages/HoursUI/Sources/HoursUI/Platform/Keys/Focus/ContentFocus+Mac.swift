#if os(macOS)
    import SwiftUI

    /// Keeps the focus in the content when the view that has it goes away.
    ///
    /// Without a focus, no key would reach the content any more.
    @MainActor
    enum ContentFocus {
        /// Long enough for the next view to be there, and too short for another key, in seconds.
        private static let pause = 0.02

        /// Gives the focus to the view that is now what the last one was, or to the strip when
        /// there is none.
        static func giveBack(_ stop: FocusState<ContentStop?>.Binding) {
            guard let last = stop.wrappedValue else { return }
            stop.wrappedValue = nil
            Task {
                try? await Task.sleep(for: .seconds(pause))
                guard stop.wrappedValue == nil else { return }
                stop.wrappedValue = last
                try? await Task.sleep(for: .seconds(pause))
                if stop.wrappedValue == nil { stop.wrappedValue = .strip }
            }
        }
    }
#endif
