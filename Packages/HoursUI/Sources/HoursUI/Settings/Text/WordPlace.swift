import CoreGraphics

/// Where the framed word of a sentence stands whose words change at once.
struct WordPlace: Equatable {
    /// The name of the area in which the place is told, that of the sentence.
    static let area = "sentence"

    /// Whether it is the quiet word that says that something is not used.
    let isQuiet: Bool
    /// The frame of the word in its sentence.
    let box: CGRect

    /// How far the frame moves from the upper leading corner of the sentence.
    var offset: CGSize { CGSize(width: box.minX, height: box.minY) }
}
