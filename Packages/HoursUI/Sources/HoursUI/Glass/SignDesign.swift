/// The sizes of the signs in front of the rules, in points.
enum SignDesign {
    /// Two blocks with a break between them.
    enum Work {
        static let first = 16.0
        static let second = 12.0
        static let height = 10.0
        static let gap = 4.0
        static let corner = 2.0
    }

    /// A day on site.
    enum Site {
        static let width = 20.0
        static let height = 14.0
        static let corner = 3.5
    }

    /// A day at home.
    enum Home {
        static let width = 17.0
        static let height = 11.0
        static let corner = 2.6
    }

    /// A week below its target with a line above it, and one that has reached it.
    enum Target {
        static let width = 12.0
        static let below = 8.0
        static let reached = 16.0
        static let gap = 4.0
        static let corner = 2.0
        /// From the week to its line.
        static let air = 4.0
    }

    /// The mark of today on a bar of hours, which is open on both sides of it.
    enum Today {
        static let width = 30.0
        static let height = 4.0
        static let mark = 12.0
        static let gap = 1.5
    }

    /// The room for each of them.
    static let width = 34.0
    static let height = 20.0
    /// A day off, from side to side.
    static let dot = 6.4
}
