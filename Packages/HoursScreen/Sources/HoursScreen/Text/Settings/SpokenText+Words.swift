extension SpokenText {
    /// Creates a text that is spoken as it is shown.
    init(_ words: String) {
        self.init(text: words, spoken: words)
    }
}
