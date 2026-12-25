extension SettingsSentence {
    /// Something that is set, in the middle of a sentence.
    public struct Word: Hashable, Sendable {
        private static let mostNames = 2

        /// What is set, such as “Office”, “36 h” or “no calendar”.
        public let text: String
        /// Whether it names a calendar that is missing on the device.
        public let isMissing: Bool
        /// Whether it says that something is not in use, as “not counted” does.
        ///
        /// Nothing is missing then and nobody has to answer, so only its frame tells it from the
        /// words around it. An open one looks like every other.
        public internal(set) var isQuiet = false
        /// The sentence that VoiceOver speaks, such as “Work is in Office”.
        public let spoken: String
        /// Opens the question behind the word, or closes it when it is open.
        public let step: Step
        /// Whether the choices behind the word are open.
        public let isOpen: Bool

        /// Creates a word that names no missing calendar.
        init(
            _ text: String,
            _ question: Place.Question,
            spoken: String,
            _ context: SettingsContext,
        ) {
            self.init(text, question, spoken: spoken, isMissing: false, context)
        }

        /// Creates a word.
        init(
            _ text: String,
            _ question: Place.Question,
            spoken: String,
            isMissing: Bool,
            _ context: SettingsContext,
        ) {
            self.text = text
            self.isMissing = isMissing
            self.spoken = isMissing ? Wording.Settings.spokenMissing(spoken) : spoken
            step = .tap(.settings(question))
            isOpen = context.question == question
        }

        /// Joins names so that they stay short in a sentence, such as “Office”, “Office and
        /// Shifts” or “Office and 2 more”, or returns nil when there are none.
        static func short(
            _ names: [String],
            _ joined: (String, String) -> String,
            _ formats: Formats,
        ) -> String? {
            guard let first = names.first, let last = names.dropFirst().last else {
                return names.first
            }
            guard names.count > mostNames else { return joined(first, last) }
            return joined(first, Wording.Settings.more(formats.dates.number(names.count - 1)))
        }
    }
}
