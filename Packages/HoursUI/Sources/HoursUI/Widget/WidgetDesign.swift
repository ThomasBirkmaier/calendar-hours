/// The sizes and places of the widgets, in points of the widget that was drawn.
enum WidgetDesign {
    /// The sizes of the texts.
    enum Size {
        /// The names, and the figures of the rows.
        static let name = 15.0
        /// What stands behind a large figure.
        static let unit = 17.0
        /// The causes, the age and the remaining days.
        static let note = 13.0
        /// From one line to the next one of a cause that stands there alone.
        static let line = 19.0
        /// The large figure, and how much closer than usual its digits stand.
        static let figure = 43.0
        static let tracking = -1.8
    }

    /// The days of a week.
    enum Day {
        static let corner = 3.0
        /// How large the letter in it is, and how far its foot stands below the middle: usually,
        /// and on a low day.
        static let letter = 13.0
        static let letterFoot = 4.7
        static let lowLetter = 11.0
        static let lowLetterFoot = 4.0
        /// What stays free at both sides of a day.
        static let air = 1.0
        /// How far outside the days the notches at the target begin, and how long they are.
        static let start = 2.5
        static let notch = 3.0
    }

    /// The bars.
    enum Lane {
        /// How thick they are: usually, the large one, and the one in a circle.
        static let thickness = 4.0
        static let largeThickness = 7.0
        static let roundThickness = 3.0
        /// How long their notches are: usually, and in a circle.
        static let notch = 2.5
        static let roundNotch = 2.0
        /// How far from the middle the notches begin, where it is not the thickness.
        static let startAtHours = 4.5
        static let startAtLarge = 5.5
    }

    /// The small widget.
    enum Small {
        /// The feet of the texts, where the cause and the age stand below all others.
        static let name = 31.0
        static let figure = 92.0
        static let foot = 154.0
        static let words = 158.0
        /// The middles of the lines.
        static let week = 133.0
        static let bar = 128.0
        /// How high a day of the week is.
        static let day = 16.0
        /// How far the large figure goes over the side.
        static let over = 2.0
        /// Between the figure and what stands behind it.
        static let gap = 5.0
        /// What the figure can lose of its size so that it fits.
        static let least = 0.6
    }

    /// The medium widget.
    enum Medium {
        /// The foot of a cause that stands beside the hours or there alone.
        static let first = 32.0
        /// The middle of the rail below a cause that stands there alone.
        static let rail = 146.0
        /// How high a day of the week is, beside the days on site and with a letter in it.
        static let day = 10.0
        static let dayAlone = 18.0
        /// The ends of the upright hairline.
        static let top = 18.0
        static let bottom = 152.0
        /// The edges before the right margin: where the hours and their bars end, the upright
        /// hairline, and where the days on site begin.
        static let hours = 110.0
        static let bars = 106.0
        static let line = 95.0
        static let onSite = 80.0
        /// Between the name of the week and the age of the figures.
        static let age = 8.0
        /// What the age can lose of its size before it stands there alone.
        static let less = 0.9
        /// How many lines a cause can have beside the hours, and what is added between them.
        static let lines = 2
        static let leading = 1.5
    }

    /// The rectangle on the Lock Screen.
    enum Rectangle {
        /// Between the texts and the side, and between the line and both sides.
        static let side = 2.0
        static let lineLeft = 1.0
        static let lineRight = 3.0
        /// The foot of the texts, and the middle of the line below them.
        static let foot = 24.0
        static let line = 49.0
        /// How high a day is.
        static let day = 22.0
        /// The foot of a cause in place of the line, and how many lines it can have.
        static let note = 43.0
        static let lines = 2
        /// How high a day is above the attendance rate or a cause, and where the three lines then
        /// stand below the middle of the widget.
        static let lowDay = 15.0
        static let upperFoot = -16.0
        static let middleLine = 2.0
        static let lowerFoot = 29.0
    }

    /// The circle with the figures of several periods, with places below its middle.
    enum Tally {
        /// Where a letter begins and a figure ends beside the middle, and the least space between
        /// both.
        static let left = 27.0
        static let right = 28.0
        static let gap = 2.0
        /// How large a letter is.
        static let letter = 14.0
        /// How many periods leave room for larger texts.
        static let few = 2
        /// With two periods: how large the word above them and a figure are, the feet of the word
        /// and of the first line, and from one line to the next one.
        static let subjectOfTwo = 13.0
        static let subjectFootOfTwo = -17.0
        static let figureOfTwo = 15.0
        static let footOfTwo = 5.0
        static let stepOfTwo = 21.0
        /// The same with three periods, which stand closer to each other.
        static let subjectOfThree = 12.0
        static let subjectFootOfThree = -18.0
        static let figureOfThree = 14.0
        static let footOfThree = -3.0
        static let stepOfThree = 16.0
    }

    /// The circle on the Lock Screen, with places above and below its middle.
    enum Circle {
        static let figure = 20.0
        static let tracking = -0.4
        static let figureFoot = -4.0
        /// The middle of the line and its width.
        static let line = 5.0
        static let width = 42.0
        static let labelFoot = 24.0
        /// The foot of the first line of a cause below a figure.
        static let causeFoot = 10.0
        /// How wide a figure and the word at the foot can be, and a cause in the middle.
        static let text = 62.0
        static let cause = 65.0
        /// How strong the rail is.
        static let rail = 0.6
        /// What a text can lose of its size so that it fits.
        static let least = 0.6
        /// How many lines a cause can have.
        static let lines = 2
    }

    /// The height of the drawn small and medium widget, and what lies between their texts and their
    /// sides.
    static let height = 170.0
    static let side = 16.0
}
