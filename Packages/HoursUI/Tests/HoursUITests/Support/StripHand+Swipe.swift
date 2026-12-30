@testable import HoursUI

extension StripHand {
    /// Follows two fingers whose speed does not matter, because all happens at the same time.
    func follow(_ swipe: Swipe) { follow(swipe, at: 1) }
}
