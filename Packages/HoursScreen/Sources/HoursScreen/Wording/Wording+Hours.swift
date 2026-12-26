extension Wording {
    /// The actual hours and the target hours of a period.
    enum Hours {
        /// Stands behind the actual hours where no target hours stand.
        static let unit = "h"
        /// Stands in the place of the hours of a period that is off as a whole.
        static let off = "Off"
        static let spokenOff = "off"
        static let counted = Counted(one: "hour", many: "hours")
        static let spokenEven = "as many hours as the target"

        static func behindActual(_ target: String) -> String { "/ \(target)" }
        static func withCommute(_ hours: String) -> String { "\(hours) with commute" }

        static func spokenActual(_ hours: String) -> String { "actual \(hours)" }
        static func spokenWithCommute(_ hours: String) -> String { "with the commute \(hours)" }
        static func spokenTarget(_ hours: String) -> String { "target \(hours)" }
        static func spokenOver(_ hours: String) -> String { "\(hours) over the target" }
        static func spokenUnder(_ hours: String) -> String { "\(hours) under the target" }
    }
}
