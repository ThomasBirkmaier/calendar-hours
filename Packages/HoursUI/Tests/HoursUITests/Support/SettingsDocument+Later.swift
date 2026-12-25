import Foundation
import HoursCore

extension SettingsDocument {
    /// Settings with a choice that only a later version of the app knows.
    static func later() throws -> Self {
        let choice =
            #"{"choice":{"changed":1000,"value":"blue"},"key":{"kind":"color","names":[]}}"#
        return try Self(stored: Data(#"{"choices":[\#(choice)]}"#.utf8))
    }
}
