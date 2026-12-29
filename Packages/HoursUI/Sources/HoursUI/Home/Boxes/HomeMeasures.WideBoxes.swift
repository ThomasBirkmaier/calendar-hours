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

        /// Returns the box of a figure, also while there is nothing to click, or nil for a day.
        func box(of subject: SpokenHome.Element.Subject) -> Box? {
            switch subject {
            case .hours(let unit): hours[unit]
            case .onSite(let unit): onSite[unit]
            case .day, .dayKey: nil
            }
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
                    first.map { box in
                        FigureBox(id: .hours(unit), step: figure.step, box: CGRect(box))
                    },
                    rate.flatMap { rate in
                        second.map { box in
                            FigureBox(id: .onSite(unit), step: rate.step, box: CGRect(box))
                        }
                    },
                ]
                .compactMap(\.self)
            }
        }
    }
}
