import Foundation
import HoursCore

/// A title that is selected for a list or no longer selected.
public struct TitleChange: Hashable, Sendable {
    /// The title.
    let title: EventTitle
    /// The list.
    let list: TitleList
    /// Whether the title is selected from now on.
    let isSelected: Bool

    /// Makes the change.
    func apply(to settings: inout SettingsDocument, at time: Date) {
        settings.select(title, in: list, isSelected: isSelected, at: time)
    }
}
