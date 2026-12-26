import CoreGraphics
import HoursCore
import HoursScreen

extension HomeMeasures {
    /// The boxes that take a click where the days of the week always stand.
    ///
    /// Each lies where the frame of its figure does, so a click counts right where it is answered.
    struct WideBoxes: Equatable {
        private let hours: [Period.Unit: Box]
        private let onSite: [Period.Unit: Box]

        /// The box of the hours of the week, also while there is nothing to click.
        var hoursOfWeek: CGRect? { hours[.week].map(CGRect.init) }

        /// Takes the boxes of all figures from a room.
        init(in room: Room, _ pose: Pose) {
            let boxes = { (isOnSite: Bool) in
                let all = Period.Unit.allCases.map { unit in
                    (unit, room.box(of: unit, isOnSite: isOnSite, pose))
                }
                return Dictionary(uniqueKeysWithValues: all)
            }
            (hours, onSite) = (boxes(false), boxes(true))
        }

        /// Returns the boxes of all figures that do something.
        ///
        /// The hours of the week always stand there, so a click on them only leads back to them.
        func boxes(of figures: HomeFigures) -> [FigureBox] {
            Period.Unit.allCases.flatMap { unit in
                let (figure, rate) = (figures.hours(of: unit), figures.rate(of: unit))
                let first = figure.isButton ? hours[unit] : nil
                let second = onSite[unit]
                return [
                    first.map { FigureBox(id: figure.step, box: CGRect($0)) },
                    rate.flatMap { rate in
                        second.map { FigureBox(id: rate.step, box: CGRect($0)) }
                    },
                ]
                .compactMap(\.self)
            }
        }
    }
}
