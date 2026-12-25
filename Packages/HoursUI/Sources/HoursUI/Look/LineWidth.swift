/// The widths of lines, in points.
///
/// All of them are thirds of a point. They are those of `Design.Line` in the package of the screen,
/// which does not hand them out.
enum LineWidth {
    /// Between things and around them.
    static let hair = 0.333
    /// The whole of a bar.
    static let fine = 0.667
    /// The outline of a day at home.
    static let plain = 1.0
    /// The notches at a target or a goal.
    static let target = 1.333
    /// What stands for now.
    static let now = 1.667
}
