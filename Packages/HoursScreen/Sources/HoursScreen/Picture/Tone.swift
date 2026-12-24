/// What a colour stands for.
///
/// The colours themselves lie in the asset catalogue under these names.
public enum Tone: String, CaseIterable, Sendable {
    /// Figures, names and the target.
    case ink
    /// Words and scales that stand back.
    case soft
    /// Days on site.
    case site
    /// Days at home.
    case home
    /// Today.
    case today
}
