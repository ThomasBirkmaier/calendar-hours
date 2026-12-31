import Foundation
import HoursCore
import HoursScreen

/// The weeks that somebody has chosen in the widgets.
///
/// They are no settings: they count for a few minutes only and never leave the device.
extension UserDefaults {
    /// The names of the parts of a choice.
    private enum Part {
        static let week = "week"
        static let time = "time"
    }

    /// Returns the week that somebody has chosen last in a widget, or nil without one.
    func weekChoice(in widget: WeekChooser) -> WeekChoice? {
        guard let kept = dictionary(forKey: widget.rawValue),
            let week = kept[Part.week] as? Int,
            let time = kept[Part.time] as? Date
        else { return nil }
        return WeekChoice(Weeks.week(week), at: time)
    }

    /// Keeps the week that somebody has just chosen in a widget.
    func keep(_ choice: WeekChoice, in widget: WeekChooser) {
        let week = Weeks.number(of: choice.week.days.lowerBound)
        set([Part.week: week, Part.time: choice.time], forKey: widget.rawValue)
    }
}
