import HoursScreen
import SwiftUI

/// Tells on which question of the settings a pointer rests.
///
/// One that only passes tells nothing, and one that goes from a sentence to the next does not leave
/// the picture dark between both.
struct RestingOn: ViewModifier {
    /// How long a pointer has to rest until it reads, and how long after it has left, in seconds.
    static let comes = 0.11
    static let leaves = 0.24

    /// The question below the pointer now, or nil.
    let question: Place.Question?
    /// Takes the one on which it rests from now on.
    let tell: (Place.Question?) -> Void

    func body(content: Content) -> some View {
        content
            .task(id: question) {
                let wait = question == nil ? Self.leaves : Self.comes
                guard (try? await Task.sleep(for: .seconds(wait))) != nil else { return }
                tell(question)
            }
            .onDisappear { tell(nil) }
    }
}
