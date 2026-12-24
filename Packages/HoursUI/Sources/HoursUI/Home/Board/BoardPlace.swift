import SwiftUI

/// Where a view stands on a board.
enum BoardPlace: Equatable {
    /// The view gets exactly this box.
    case box(CGRect)
    /// The view is a text, or a row of texts, that stands on a line.
    case text(TextPlace)

    /// Puts a view in this place on a board.
    func put(_ view: LayoutSubview, on board: CGRect) {
        switch self {
        case .box(let box):
            let corner = CGPoint(x: board.minX + box.minX, y: board.minY + box.minY)
            view.place(at: corner, proposal: ProposedViewSize(box.size))
        case .text(let place):
            let space = ProposedViewSize(width: place.width, height: nil)
            let size = view.dimensions(in: space)
            let corner = CGPoint(
                x: board.minX + place.left(of: size.width),
                y: board.minY + place.foot - size[.firstTextBaseline],
            )
            view.place(at: corner, proposal: space)
        }
    }
}
