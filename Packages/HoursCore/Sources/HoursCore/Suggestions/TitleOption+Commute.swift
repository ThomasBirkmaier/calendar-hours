extension TitleOption {
    private static let commuteWords: Set<String> = [
        "commute", "train", "pendeln", "fahrt", "anfahrt", "heimfahrt", "zug", "arbeitsweg",
    ]

    /// Whether a word in the title speaks for a commute.
    var speaksForCommute: Bool {
        Words(of: title.text).contain(anyOf: Self.commuteWords)
    }
}
