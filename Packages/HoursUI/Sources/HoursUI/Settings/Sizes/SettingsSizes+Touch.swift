extension SettingsSizes {
    /// The numbers for a finger.
    private enum Touch {
        static let sentence = 22.0
        static let introduction = 34.0
        static let choice = 44.0
        static let row = 48.0
        static let box = 22.0
        static let corner = 6.0
        static let button = 44.0
        static let cross = 7.0
        static let links = 40.0
        static let left = 14.0
        static let right = 8.0
    }

    /// The sizes on a phone.
    static let touch = Self(
        sentence: Touch.sentence,
        introduction: Touch.introduction,
        choice: Touch.choice,
        holiday: Touch.row,
        target: Touch.row,
        name: HomeDesign.Size.name,
        evidence: HomeDesign.Size.small,
        note: HomeDesign.Size.note,
        nameOfHoliday: HomeDesign.Size.small,
        box: Touch.box,
        corner: Touch.corner,
        button: Touch.button,
        cross: Touch.cross,
        links: Touch.links,
        left: Touch.left,
        right: Touch.right,
        signs: 1,
    )
}
