#if os(macOS)
    import SwiftUI

    /// The stops of the Tab key inside a view, from the first to the last.
    struct TabStops: PreferenceKey {
        static let defaultValue: [ContentStop] = []

        static func reduce(value: inout [ContentStop], nextValue: () -> [ContentStop]) {
            value += nextValue()
        }
    }
#endif
