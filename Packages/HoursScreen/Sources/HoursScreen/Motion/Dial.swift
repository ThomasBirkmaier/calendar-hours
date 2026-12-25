import Foundation

/// The short hold of the cursor at each week, as a dial has it.
///
/// The strip is seen a little beside the place to which a finger or a spring has brought it: it
/// goes slower around the middle of a week and faster between two weeks. In the middle and
/// halfway to the next one both places are the same, so the week under the cursor is the same too.
struct Dial: Hashable {
    /// A whole week, as an angle.
    private static let turn = Double.pi + Double.pi
    /// After so many rounds the place is as exact as a number can be.
    private static let rounds = 6

    /// How much slower the strip goes in the middle of a week, as a part of its speed.
    let depth: Double

    /// Returns where the strip is seen that has been brought to a place.
    func seen(from place: Double) -> Double {
        place - depth * Foundation.sin(angle(place)) / Self.turn
    }

    /// Returns the place to which the strip has been brought when it is seen somewhere.
    ///
    /// The formula has no solution for the place, so each round corrects the last one.
    func place(seen: Double) -> Double {
        (0..<Self.rounds)
            .reduce(seen) { place, _ in
                place - (self.seen(from: place) - seen) / (1 - depth * Foundation.cos(angle(place)))
            }
    }

    /// Returns how far a place is away from the middle of the nearest week.
    private func angle(_ place: Double) -> Double { Self.turn * (place - place.rounded()) }
}
