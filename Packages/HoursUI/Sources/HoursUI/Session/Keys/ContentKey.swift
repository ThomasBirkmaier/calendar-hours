import SwiftUI

/// What a key without the Command key does to the weeks.
enum ContentKey: Equatable {
    /// The strip goes a number of weeks on, or back for a negative number.
    case weeks(Int)
    /// The strip frames the next longer time.
    case longer
    /// The strip frames the next shorter time.
    case shorter

    private static let page = 4

    /// Creates what a key does, or nil when it has no meaning.
    init?(_ key: KeyEquivalent) {
        switch key {
        case .leftArrow: self = .weeks(-1)
        case .rightArrow: self = .weeks(1)
        case .pageUp: self = .weeks(-Self.page)
        case .pageDown: self = .weeks(Self.page)
        case .upArrow: self = .longer
        case .downArrow: self = .shorter
        default: return nil
        }
    }
}
