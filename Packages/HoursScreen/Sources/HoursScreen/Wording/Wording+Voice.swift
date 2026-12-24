extension Wording {
    /// What VoiceOver alone says.
    enum Voice {
        static func sentences(_ sentences: [String]) -> String {
            sentences.joined(separator: ". ")
        }
    }
}
