#if os(macOS)
    extension SettingsSizes {
        /// The numbers for a pointer.
        private enum Pointer {
            static let sentence = 20.0
            static let introduction = 32.0
            static let choice = 34.0
            static let holiday = 40.0
            static let target = 38.0
            static let name = 15.0
            static let evidence = 13.0
            static let note = 12.0
            static let nameOfHoliday = 14.0
            static let box = 18.0
            static let corner = 5.0
            static let button = 30.0
            static let cross = 5.5
            static let links = 36.0
            static let left = 7.4
            static let right = 1.0
            /// The square of a sign, and the one that a finger gets.
            static let sign = 15.0
            static let signOfTouch = 18.0
        }

        /// The sizes in the window of a Mac.
        static let pointer = Self(
            sentence: Pointer.sentence,
            introduction: Pointer.introduction,
            choice: Pointer.choice,
            holiday: Pointer.holiday,
            target: Pointer.target,
            name: Pointer.name,
            evidence: Pointer.evidence,
            note: Pointer.note,
            nameOfHoliday: Pointer.nameOfHoliday,
            box: Pointer.box,
            corner: Pointer.corner,
            button: Pointer.button,
            cross: Pointer.cross,
            links: Pointer.links,
            left: Pointer.left,
            right: Pointer.right,
            signs: Pointer.sign / Pointer.signOfTouch,
        )
    }
#endif
