extension Wording {
    /// The actual hours and the target hours of a period.
    enum Hours {
        /// Stands behind the actual hours where no target hours stand.
        static let unit = "h"
        static let spokenEven = "as many hours as the target"

        static func behindActual(_ target: String) -> String { "/ \(target)" }

        static func spokenOne(_ number: String) -> String { "\(number) hour" }
        static func spokenMany(_ number: String) -> String { "\(number) hours" }
        static func spokenActual(_ hours: String) -> String { "actual \(hours)" }
        static func spokenTarget(_ hours: String) -> String { "target \(hours)" }
        static func spokenOver(_ hours: String) -> String { "\(hours) over the target" }
        static func spokenUnder(_ hours: String) -> String { "\(hours) under the target" }
    }
}
