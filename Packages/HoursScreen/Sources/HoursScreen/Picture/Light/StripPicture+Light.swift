extension StripPicture {
    /// Returns the picture as it is seen in a light.
    public func lit(by light: Light) -> Self {
        var picture = self
        picture.light = light
        return picture
    }
}

extension MonthLabel {
    /// Returns the label as it is seen in a light.
    ///
    /// - Parameters:
    ///   - light: The light.
    ///   - showsDays: Whether the figure is an attendance rate, and not hours.
    /// - Returns: The label, with less of it seen when its parts step back.
    func lit(by light: Light, showsDays: Bool) -> Self {
        Self(
            id: id,
            name: name.lit(by: light, as: .scale),
            figure: figure?.lit(by: light, as: showsDays ? .rateOfMonth : .hours),
        )
    }
}
