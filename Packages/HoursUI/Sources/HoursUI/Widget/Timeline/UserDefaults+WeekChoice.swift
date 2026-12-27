import Foundation
import HoursCore
import HoursScreen

extension UserDefaults {
    /// The names of the choice and of its parts.
    private enum ChoiceName {
        static let choice = "widget-week"
        static let week = "week"
        static let time = "time"
    }

    /// The week that somebody has chosen last in a widget, or nil without one.
    ///
    /// It is no setting: it counts for a few minutes only and never leaves the device.
    var weekChoice: WeekChoice? {
        get {
            guard let kept = dictionary(forKey: ChoiceName.choice),
                let week = kept[ChoiceName.week] as? Int,
                let time = kept[ChoiceName.time] as? Date
            else { return nil }
            return WeekChoice(Weeks.week(week), at: time)
        }
        set {
            let parts = newValue.map { choice -> [String: Any] in
                let week = Weeks.number(of: choice.week.days.lowerBound)
                return [ChoiceName.week: week, ChoiceName.time: choice.time]
            }
            set(parts, forKey: ChoiceName.choice)
        }
    }
}
