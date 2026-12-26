import Foundation
import HoursCore

extension EventTitle {
    /// The text of the title in one line, or nothing for an event without one.
    ///
    /// A calendar can hold a title in several lines, but it has a single one wherever it stands.
    var line: String {
        text.split(whereSeparator: \.isNewline)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }

    /// The text of the title in one line, or what stands for an event without one.
    var name: String {
        let written = line
        return written.isEmpty ? Wording.Titles.noTitle : written
    }
}
