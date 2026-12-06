import SwiftUI

/// Flecker's icons, drawn from the prototypes' SVG paths (app/SPEC.md, section 10). Each is drawn in its viewBox and
/// scaled evenly into the frame it's given; stroke them in the colour the screen asks for.
struct Icon: Shape {
    let box: CGSize
    let draw: (inout Path) -> Void

    func path(in rect: CGRect) -> Path {
        var p = Path()
        draw(&p)
        let s = min(rect.width / box.width, rect.height / box.height)
        let dx = rect.minX + (rect.width - box.width * s) / 2, dy = rect.minY + (rect.height - box.height * s) / 2
        return p.applying(CGAffineTransform(a: s, b: 0, c: 0, d: s, tx: dx, ty: dy))
    }
}

private func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x, y: y) }

extension Icon {
    /// The camera's way to the library: two stacked frames. viewBox 27 by 23.
    static let library = Icon(box: CGSize(width: 27, height: 23)) { p in
        p.addRoundedRect(in: CGRect(x: 2.6, y: 6.6, width: 17.8, height: 13.8), cornerSize: CGSize(width: 1.6, height: 1.6))
        p.move(to: pt(6.6, 3.4)); p.addLine(to: pt(22.4, 3.4))
        p.addCurve(to: pt(24.4, 5.4), control1: pt(23.5, 3.4), control2: pt(24.4, 4.3))
        p.addLine(to: pt(24.4, 16.8))
    }

    /// The film word's chevron, pointing up. viewBox 12 by 8.
    static let chevronUp = Icon(box: CGSize(width: 12, height: 8)) { p in
        p.move(to: pt(1, 6.5)); p.addLine(to: pt(6, 1.5)); p.addLine(to: pt(11, 6.5))
    }

    /// The library's way back to the camera. viewBox 25 by 20.
    static let camera = Icon(box: CGSize(width: 25, height: 20)) { p in
        p.move(to: pt(2.6, 6.6))
        p.addCurve(to: pt(4.6, 4.6), control1: pt(2.6, 5.5), control2: pt(3.5, 4.6))
        p.addLine(to: pt(7.8, 4.6)); p.addLine(to: pt(9.5, 2.3)); p.addLine(to: pt(15.5, 2.3))
        p.addLine(to: pt(17.2, 4.6)); p.addLine(to: pt(20.4, 4.6))
        p.addCurve(to: pt(22.4, 6.6), control1: pt(21.5, 4.6), control2: pt(22.4, 5.5))
        p.addLine(to: pt(22.4, 16.2))
        p.addCurve(to: pt(20.4, 18.2), control1: pt(22.4, 17.3), control2: pt(21.5, 18.2))
        p.addLine(to: pt(4.6, 18.2))
        p.addCurve(to: pt(2.6, 16.2), control1: pt(3.5, 18.2), control2: pt(2.6, 17.3))
        p.closeSubpath()
        p.addEllipse(in: CGRect(x: 12.5 - 3.9, y: 11.2 - 3.9, width: 7.8, height: 7.8))
    }

    /// The library's film filter. viewBox 20 by 14.
    static let filter = Icon(box: CGSize(width: 20, height: 14)) { p in
        p.move(to: pt(2, 2.5)); p.addLine(to: pt(18, 2.5))
        p.move(to: pt(5, 7)); p.addLine(to: pt(15, 7))
        p.move(to: pt(8, 11.5)); p.addLine(to: pt(12, 11.5))
    }

    /// The photo view's way back. Drawn in its 44 by 44 button.
    static let back = Icon(box: CGSize(width: 44, height: 44)) { p in
        p.move(to: pt(24.35, 16)); p.addLine(to: pt(18.34, 22)); p.addLine(to: pt(24.35, 28))
    }

    static let share = Icon(box: CGSize(width: 24, height: 24)) { p in
        p.move(to: pt(12, 3.5)); p.addLine(to: pt(12, 14.5))
        p.move(to: pt(8.2, 7.2)); p.addLine(to: pt(12, 3.5)); p.addLine(to: pt(15.8, 7.2))
        p.move(to: pt(8.8, 10)); p.addLine(to: pt(7, 10))
        p.addArc(tangent1End: pt(5.5, 10), tangent2End: pt(5.5, 11.5), radius: 1.5)
        p.addLine(to: pt(5.5, 19.5))
        p.addArc(tangent1End: pt(5.5, 21), tangent2End: pt(7, 21), radius: 1.5)
        p.addLine(to: pt(17, 21))
        p.addArc(tangent1End: pt(18.5, 21), tangent2End: pt(18.5, 19.5), radius: 1.5)
        p.addLine(to: pt(18.5, 11.5))
        p.addArc(tangent1End: pt(18.5, 10), tangent2End: pt(17, 10), radius: 1.5)
        p.addLine(to: pt(15.2, 10))
    }

    static let turn = Icon(box: CGSize(width: 24, height: 24)) { p in
        p.addRoundedRect(in: CGRect(x: 4, y: 9.5, width: 10.5, height: 10.5), cornerSize: CGSize(width: 1.2, height: 1.2))
        p.move(to: pt(8.5, 5.5)); p.addLine(to: pt(14, 5.5))
        p.addArc(tangent1End: pt(18.5, 5.5), tangent2End: pt(18.5, 10), radius: 4.5)
        p.addLine(to: pt(18.5, 12.5))
        p.move(to: pt(16.3, 10.6)); p.addLine(to: pt(18.5, 12.8)); p.addLine(to: pt(20.7, 10.6))
    }

    static let details = Icon(box: CGSize(width: 24, height: 24)) { p in
        p.addEllipse(in: CGRect(x: 12 - 8.8, y: 12 - 8.8, width: 17.6, height: 17.6))
        p.move(to: pt(12, 10.8)); p.addLine(to: pt(12, 16.5))
        p.addEllipse(in: CGRect(x: 12 - 0.55, y: 7.9 - 0.55, width: 1.1, height: 1.1))
    }

    static let delete = Icon(box: CGSize(width: 24, height: 24)) { p in
        p.move(to: pt(4.5, 6.5)); p.addLine(to: pt(19.5, 6.5))
        p.move(to: pt(9.5, 6.5)); p.addLine(to: pt(9.5, 4.8))
        p.addCurve(to: pt(10.7, 3.5), control1: pt(9.5, 4.1), control2: pt(10, 3.5))
        p.addLine(to: pt(13.3, 3.5))
        p.addCurve(to: pt(14.5, 4.8), control1: pt(14, 3.5), control2: pt(14.5, 4.1))
        p.addLine(to: pt(14.5, 6.5))
        p.move(to: pt(6.5, 6.5)); p.addLine(to: pt(7.4, 19.1))
        p.addCurve(to: pt(8.9, 20.5), control1: pt(7.5, 19.9), control2: pt(8.1, 20.5))
        p.addLine(to: pt(15.1, 20.5))
        p.addCurve(to: pt(16.6, 19.1), control1: pt(15.9, 20.5), control2: pt(16.5, 19.9))
        p.addLine(to: pt(17.5, 6.5))
        p.move(to: pt(10, 10.5)); p.addLine(to: pt(10, 16.5))
        p.move(to: pt(14, 10.5)); p.addLine(to: pt(14, 16.5))
    }
}

extension Shape {
    /// A thin icon stroke, as the prototypes draw them: round caps and joins.
    func line(_ color: Color, _ width: CGFloat) -> some View {
        stroke(color, style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
    }
}

extension View {
    /// Places words so their first baseline sits `y` from the top of the screen, with their leading edge, centre or
    /// trailing edge at `x`. The prototypes give every line of words by its baseline. Use inside a full-screen
    /// ZStack(alignment: .topLeading); offsets never change the layout around them.
    @ViewBuilder
    func at(baseline y: CGFloat, x: CGFloat, size: CGFloat, _ edge: HorizontalAlignment = .leading) -> some View {
        let top = y - Garamond.ascent(size)
        switch edge {
        case .trailing: fixedSize().frame(width: x, alignment: .trailing).offset(y: top)
        case .center: fixedSize().frame(width: x * 2, alignment: .center).offset(y: top)
        default: fixedSize().offset(x: x, y: top)
        }
    }

    /// Places a view with its top left corner at (x, y) in the enclosing ZStack(alignment: .topLeading).
    func at(_ x: CGFloat, _ y: CGFloat) -> some View { offset(x: x, y: y) }
}
