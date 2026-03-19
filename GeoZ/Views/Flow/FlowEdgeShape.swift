import SwiftUI

struct FlowEdgeShape: Shape {
    let pathDescriptor: EdgePathDescriptor

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: pathDescriptor.from)
        path.addCurve(
            to: pathDescriptor.to,
            control1: pathDescriptor.controlPoints[0],
            control2: pathDescriptor.controlPoints[1]
        )

        let arrowSize: CGFloat = 8
        let angle = atan2(pathDescriptor.to.y - pathDescriptor.controlPoints[1].y, pathDescriptor.to.x - pathDescriptor.controlPoints[1].x)
        let p1 = CGPoint(
            x: pathDescriptor.to.x - arrowSize * cos(angle - .pi / 6),
            y: pathDescriptor.to.y - arrowSize * sin(angle - .pi / 6)
        )
        let p2 = CGPoint(
            x: pathDescriptor.to.x - arrowSize * cos(angle + .pi / 6),
            y: pathDescriptor.to.y - arrowSize * sin(angle + .pi / 6)
        )

        path.move(to: pathDescriptor.to)
        path.addLine(to: p1)
        path.move(to: pathDescriptor.to)
        path.addLine(to: p2)
        return path
    }
}
