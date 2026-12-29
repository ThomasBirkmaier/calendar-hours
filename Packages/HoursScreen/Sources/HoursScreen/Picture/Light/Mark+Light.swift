extension Mark {
    /// Returns the mark as it is seen in a light.
    ///
    /// Days on site and at home are known by their tone. Fine lines stay, because they hold the
    /// picture together, and so does now, which is never pale. What takes something away does so
    /// to the end, otherwise this would shine through.
    ///
    /// - Parameters:
    ///   - light: The light.
    ///   - part: What the mark belongs to when it is neither of these.
    /// - Returns: The mark, with less of it seen when its part steps back.
    func lit(by light: Light, as part: Light.Part) -> Self {
        switch tone {
        case .site, .siteText, .siteAway, .awayText: faded(to: light[.site])
        case .home, .homeAway: faded(to: light[.home])
        case .ink, .soft, .rail: faded(to: light[part])
        case .line, .edge, .now, .pane, .open: self
        }
    }
}

extension [Mark] {
    /// Returns the marks as they are seen in a light.
    func lit(by light: Light, as part: Light.Part) -> Self {
        light == .full ? self : map { $0.lit(by: light, as: part) }
    }
}
