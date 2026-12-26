#if os(macOS)
    import CoreGraphics

    /// Where the window of the settings opens for the first time.
    ///
    /// All places are told from the upper left corner of the first display, downwards.
    struct SettingsSpot {
        private typealias Design = SettingsWindowDesign.Place

        /// The window with the figures.
        let figures: CGRect
        /// How far down the times above the days of its week end.
        let times: Double
        /// What the menu bar and the Dock leave of the display.
        let display: CGRect

        /// Returns the upper left corner of the window.
        ///
        /// It opens beside the window with the figures, on the right or else on the left. Without
        /// room there it lies over it, below the week and its times.
        ///
        /// - Parameter size: The size of the window.
        /// - Returns: The corner.
        func corner(for size: CGSize) -> CGPoint {
            let right = figures.maxX + Design.beside
            let left = figures.minX - Design.beside - size.width
            let corner =
                if right + size.width <= display.maxX {
                    CGPoint(x: right, y: figures.minY)
                } else if left >= display.minX {
                    CGPoint(x: left, y: figures.minY)
                } else {
                    CGPoint(x: display.minX + Design.edge, y: times + Design.belowTimes)
                }
            let lowest = display.maxY - Design.edge - size.height
            return CGPoint(x: corner.x, y: max(min(corner.y, lowest), display.minY))
        }
    }
#endif
