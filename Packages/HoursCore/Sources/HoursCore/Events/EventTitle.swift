import Foundation

/// The title of an event.
///
/// Two titles are equal when they differ only in upper and lower case or in spaces at their ends.
public struct EventTitle: Sendable {
    /// The title as the calendar holds it.
    public let text: String

    private let key: String

    /// Creates a title from the text that the calendar holds.
    public init(_ text: String) {
        self.text = text
        key = text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }
}

extension EventTitle: Codable {
    /// Reads a title that was stored as its text.
    public init(from decoder: any Decoder) throws {
        self.init(try decoder.singleValueContainer().decode(String.self))
    }

    /// Stores the title as its text.
    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(text)
    }
}

extension EventTitle: Hashable {
    /// Returns whether two titles mean the same.
    public static func == (left: Self, right: Self) -> Bool {
        left.key == right.key
    }

    /// Feeds what the title means into a hasher.
    public func hash(into hasher: inout Hasher) {
        hasher.combine(key)
    }
}
