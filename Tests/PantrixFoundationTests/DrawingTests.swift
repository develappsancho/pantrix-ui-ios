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
