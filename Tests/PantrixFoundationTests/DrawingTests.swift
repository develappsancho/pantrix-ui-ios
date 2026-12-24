import SwiftUI
import Testing

@testable import PantrixFoundation

struct DrawingTests {
    private func ink(_ direction: LayoutDirection = .leftToRight, @ViewBuilder of content: () -> some View) throws
        -> Ink
    {
        try #require(Ink { content().environment(\.layoutDirection, direction) })
    }

    @Test func `a picture of a themed view shows the view alone`() throws {
        let ink = try #require(Ink { PantrixTheme { Color.clear.frame(width: 20, height: 20) } })
        #expect(ink.bounds.isNull)
    }

    @Test func `an icon that points turns round in a language written from the right, and no other`() throws {
        for icon in PantrixVector.all {
            let left = try ink { icon.fill(.black).frame(width: 48, height: 48) }
            let right = try ink(.rightToLeft) { icon.fill(.black).frame(width: 48, height: 48) }
            #expect(right.isSame(as: icon.isMirrored ? left.mirrored : left), "\(icon.name)")
        }
        #expect(PantrixVector.chevronForward.isMirrored)
        #expect(!PantrixVector.check.isMirrored)
    }

    @Test func `a corner is where a line starts, in either direction`() throws {
        let shape = PantrixShape.rounded(topLeading: 30)
        let left = try ink { shape.fill(.black).frame(width: 60, height: 60) }
        #expect(!left.isDark(1, 1) && left.isDark(58, 1))
        let right = try ink(.rightToLeft) { shape.fill(.black).frame(width: 60, height: 60) }
        #expect(right.isDark(1, 1) && !right.isDark(58, 1))
    }

    @Test(arguments: [LayoutDirection.leftToRight, .rightToLeft])
    func `a shadow falls the same way in either direction`(_ direction: LayoutDirection) throws {
        let shadow = PantrixShadow(PantrixShadowLayer(color: .black, offsetX: 10, offsetY: 5, spread: 2))
        let drawn = try ink(direction) {
            Color.clear.frame(width: 40, height: 40).pantrixShadow(shadow, in: .rectangle).padding(20)
        }
        #expect(drawn.bounds == CGRect(x: 28, y: 23, width: 44, height: 44))
    }

    @Test func `a blur fades the edge out by as much as a page's does`() throws {
        func edge(_ blur: CGFloat) throws -> CGRect {
            let shadow = PantrixShadow(PantrixShadowLayer(color: .black, blur: blur))
            return try ink {
                Color.clear.frame(width: 60, height: 60).pantrixShadow(shadow, in: .rectangle).padding(30)
            }.bounds
        }
        #expect(try edge(0) == CGRect(x: 30, y: 30, width: 60, height: 60))
        let blurred = try edge(16)
        // A blur of 16 fades from 8 points inside the edge's place to 8 points past it and a little more.
        #expect(blurred.minX < 26 && blurred.minX > 12, "\(blurred)")
        #expect(blurred.midX == 60 && blurred.midY == 60)
    }

    @Test func `a press lays a light cover over what is pressed, in its shape`() throws {
        func cover(isPressed: Bool, color: Color? = nil) throws -> Ink {
            try ink {
                Color.white.frame(width: 60, height: 60)
                    .modifier(
                        PressCover(isPressed: isPressed, color: color, opacity: 0.5, shape: .rounded(topLeading: 30))
                    )
                    .environment(\.pantrixTheme, PantrixThemeValues())
            }
        }
        #expect(try cover(isPressed: false).bounds.isNull)
        let pressed = try cover(isPressed: true)
        #expect(pressed.isDark(30, 30) && !pressed.isDark(1, 1))
        #expect(try cover(isPressed: true, color: .white).bounds.isNull)
    }

    @Test func `a ring stands past the edge by its own width, and inside it where it is told to`() throws {
        func ring(isFocused: Bool = true, inset: Bool = false) throws -> CGRect {
            try ink {
                Color.clear.frame(width: 40, height: 40)
                    .focusRing(isFocused, shape: .rounded(8), color: .black, width: 2, inset: inset)
                    .padding(20)
            }.bounds
        }
        let outside = try ring()
        #expect(outside == CGRect(x: 16, y: 16, width: 48, height: 48))
        let inside = try ring(inset: true)
        #expect(inside == CGRect(x: 20, y: 20, width: 40, height: 40))
        #expect(try ring(isFocused: false).isNull)
    }
}

/// An app's own icons, in an SVG's words.
@MainActor
struct OwnIconTests {
    private func path(_ text: String) -> Path { SVGPathReader.path(text) }

    @Test(arguments: [
        // The same line in every way an SVG may write it.
        "M 5 12 L 19 12", "M5 12h14", "m5 12 14 0", "M5,12H19", "M5 12 19 12", "M5 12l14 0", "M.5e1 12h1.4e+1"
    ])
    func `a line is read however it is written`(_ text: String) {
        #expect(path(text).boundingRect == CGRect(x: 5, y: 12, width: 14, height: 0))
        #expect(path(text).currentPoint == CGPoint(x: 19, y: 12))
    }

    @Test func `numbers may touch where one ends`() {
        #expect(path("m12 5 7 7-7 7").boundingRect == CGRect(x: 12, y: 5, width: 7, height: 14))
        #expect(path("M1.5.5l.5.5").currentPoint == CGPoint(x: 2, y: 1))
    }

    @Test func `an arc goes the way its flags say`() {
        // Half a circle over the line, and the other half under it.
        let over = path("M4 12a8 8 0 0 1 16 0").boundingRect
        let under = path("M4 12a8 8 0 0 0 16 0").boundingRect
        #expect(abs(over.minY - 4) < 0.05 && abs(over.maxY - 12) < 0.05)
        #expect(abs(under.minY - 12) < 0.05 && abs(under.maxY - 20) < 0.05)
        // The flags may stand against what follows them.
        #expect(path("M4 12a8 8 0 0116 0").boundingRect == over)
        // A radius too small for the way is made as large as it has to be, and an ellipse keeps its two.
        #expect(abs(path("M4 12a1 1 0 0 1 16 0").boundingRect.minY - 4) < 0.05)
        #expect(abs(path("M4 12a8 4 0 0 1 16 0").boundingRect.minY - 8) < 0.05)
        #expect(path("M4 12a8 8 0 1 1 0 0.001").boundingRect.width > 15)
    }

    @Test func `curves go on smoothly from the one before`() {
        let first = "M0 0C0 4 4 8 8 8"
        #expect(path("\(first)S16 12 16 16").cgPath == path("\(first)C12 8 16 12 16 16").cgPath)
        #expect(path("M0 0Q4 8 8 8T16 16").cgPath == path("M0 0Q4 8 8 8Q12 8 16 16").cgPath)
        #expect(path("M2 2h4v4z").currentPoint == CGPoint(x: 2, y: 2))
    }

    @Test func `what cannot be read ends the drawing and breaks nothing`() {
        #expect(path("").isEmpty)
        #expect(path("M5 12h14 L 3").currentPoint == CGPoint(x: 19, y: 12))
        #expect(path("hello").isEmpty)
    }

    @Test func `an icon of the app's own is drawn on the grid of the library's`() {
        let arrow = PantrixVector("arrow", isMirrored: true, lines: ["M5 12h14", "m12 5 7 7-7 7"])
        let bounds = arrow.path(in: CGRect(x: 0, y: 0, width: 48, height: 48)).boundingRect
        // Two units of line stand round it, here twice as large.
        #expect(abs(bounds.minX - 8) < 0.1 && abs(bounds.maxX - 40) < 1.5 && abs(bounds.minY - 8) < 0.1)
        #expect(arrow == PantrixVector("arrow", isMirrored: true, lines: ["M5 12h14", "m12 5 7 7-7 7"]))
        let dot = PantrixVector("dot", lines: [], fills: ["M8 8h8v8h-8z"]).path(
            in: CGRect(x: 0, y: 0, width: 24, height: 24)
        )
        #expect(dot.boundingRect == CGRect(x: 8, y: 8, width: 8, height: 8))
    }
}
