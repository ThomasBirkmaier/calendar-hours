@testable import HoursUI

extension StartOptions {
    /// Reads the options from texts instead of the arguments of a start.
    init(_ texts: [String: String], isAllowed: Bool) {
        self.init({ texts[$0] }, isAllowed: isAllowed)
    }
}
