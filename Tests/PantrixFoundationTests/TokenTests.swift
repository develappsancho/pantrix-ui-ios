import SwiftUI
import Testing

@testable import PantrixFoundation

struct TokenTests {
    private nonisolated static let themes = ["light": PantrixColors.light, "dark": .dark]

    /// A colour by its value in the token file: `#2563eb`, `#00000052` or `{blue-600}`.
    private func color(_ value: String, in tokens: Pinned.Tokens) throws -> Color {
        if value.hasPrefix("{") {
            let name = String(value.dropFirst().dropLast())
            return try color(#require(tokens.color[name], "\(name)"), in: tokens)
        }
        let digits = try #require(UInt32(value.dropFirst(), radix: 16))
        guard value.count == 9 else { return Color(hex: digits) }
        return Color(hex: digits >> 8, opacity: Double(digits & 0xFF) / 255)
    }

    private func isSame(_ one: Color, _ other: Color) -> Bool {
        let (one, other) = (ColorComponents(one), ColorComponents(other))
        // An opacity is written in the token file as one of 255 steps.
        return [one.red - other.red, one.green - other.green, one.blue - other.blue, one.alpha - other.alpha]
            .allSatisfy { abs($0) < 0.003 }
    }

    @Test(arguments: themes.keys.sorted())
    func `the colours are the Compose Multiplatform library's`(_ theme: String) throws {
        let tokens = try Pinned.tokens()
        let colors = try #require(Self.themes[theme])
        var named: [String: Color] = [
            "background": colors.background, "surface": colors.surface, "on-surface": colors.onSurface,
            "disabled-container": colors.disabledContainer, "disabled-content": colors.disabledContent,
            "text-primary": colors.textPrimary, "text-secondary": colors.textSecondary,
            "text-disabled": colors.textDisabled, "text-inverse": colors.textInverse, "border": colors.border,
            "border-hover": colors.borderHover, "border-strong": colors.borderStrong, "divider": colors.divider,
            "focus-ring": colors.focusRing, "scrim": colors.scrim
        ]
        for (name, role) in zip(["primary", "success", "info", "warning", "danger", "neutral"], colors.roles) {
            named["\(name)-color"] = role.color
            named["\(name)-on-color"] = role.onColor
            named["\(name)-container"] = role.container
            named["\(name)-on-container"] = role.onContainer
        }
        for (index, color) in colors.chart.enumerated() { named["chart-\(index + 1)"] = color }
        for (name, scale) in PantrixPalette.all {
            for child in Mirror(reflecting: scale).children {
                let shade = try #require(child.label?.dropFirst("shade".count))
                named["\(name)-\(shade)"] = child.value as? Color
            }
        }
        #expect(Set(named.keys) == Set(tokens.color.tokens.map(\.name)))
        for token in tokens.color.tokens {
            let wanted = try color(theme == "dark" ? token.value.dark : token.value.light, in: tokens)
            let written = try #require(named[token.name])
            #expect(isSame(written, wanted), "\(token.name)")
        }
    }

    @Test func `the scales are the Compose Multiplatform library's`() throws {
        let tokens = try Pinned.tokens()
        func check(_ group: Pinned.Tokens.Group, _ prefix: String, _ values: [String: Double]) {
            #expect(Set(group.tokens.map(\.name)) == Set(values.keys.map { "\(prefix)-\($0)" }))
            for (name, value) in values { #expect(number(group["\(prefix)-\(name)"]) == value, "\(prefix)-\(name)") }
        }
        let space = PantrixSpacing()
        check(
            tokens.spacing,
            "space",
            [
                "none": space.none, "xs": space.xs, "sm": space.sm, "md": space.md, "lg": space.lg, "xl": space.xl,
                "xxl": space.xxl
            ]
        )
        let lift = PantrixElevation()
        check(
            tokens.elevation,
            "elevation",
            ["none": lift.none, "sm": lift.sm, "md": lift.md, "lg": lift.lg, "xl": lift.xl]
        )
        check(
            tokens.density,
            "density",
            [
                "compact": PantrixDensity.compact.scale, "comfortable": PantrixDensity.comfortable.scale,
                "spacious": PantrixDensity.spacious.scale
            ]
        )
        let icons = PantrixIconSizes()
        check(
            tokens.iconSize,
            "icon-size",
            ["xs": icons.xs, "sm": icons.sm, "md": icons.md, "lg": icons.lg, "xl": icons.xl]
        )
        check(
            tokens.opacity,
            "opacity",
            [
                "hover": PantrixOpacity.hover, "press": PantrixOpacity.press, "switch-off": PantrixOpacity.switchOff,
                "line-on-fill": PantrixOpacity.lineOnFill, "disabled-on-fill": PantrixOpacity.disabledOnFill,
                "quiet-on-fill": PantrixOpacity.quietOnFill
            ]
        )
        let motion = PantrixMotion()
        check(
            tokens.duration,
            "duration",
            ["fast": motion.fast * 1000, "normal": motion.normal * 1000, "slow": motion.slow * 1000]
        )
        let shapes = PantrixShapes()
        for (name, shape) in ["xs": shapes.xs, "sm": shapes.sm, "md": shapes.md, "lg": shapes.lg, "xl": shapes.xl] {
            let radius = try #require(number(tokens.radius["radius-\(name)"]))
            #expect(shape == .rounded(radius), "\(name)")
        }
        #expect(shapes.none == .rectangle)
        #expect(shapes.full == .capsule)
    }

    @Test func `the shadows are the Compose Multiplatform library's`() throws {
        let tokens = try Pinned.tokens().shadow
        let shadows = PantrixShadows()
        for (name, shadow) in ["xs": shadows.xs, "sm": shadows.sm, "md": shadows.md, "lg": shadows.lg, "xl": shadows.xl]
        {
            // As a page writes them: `0 4px 6px -1px #0000001a, 0 2px 4px -1px #0000000f`.
            let layers = try #require(tokens["shadow-role-\(name)"]).split(separator: ", ")
            #expect(layers.count == shadow.layers.count, "\(name)")
            for (text, layer) in zip(layers, shadow.layers) {
                let parts = text.split(separator: " ").map(String.init)
                let numbers = parts.dropLast().compactMap { number($0) }.map { CGFloat($0) } + [0]
                #expect([layer.offsetX, layer.offsetY, layer.blur, layer.spread] == Array(numbers.prefix(4)), "\(name)")
                let digits = try #require(UInt32(parts[parts.count - 1].dropFirst(), radix: 16))
                let wanted = Color(hex: digits >> 8, opacity: Double(digits & 0xFF) / 255)
                #expect(isSame(layer.color, wanted), "\(name)")
            }
        }
    }

    @Test func `the type scale is the Compose Multiplatform library's`() throws {
        let scale = PantrixTypography.standard
        let groups = try Pinned.tokens().type.groups
        let styles = groups.flatMap { group in group.styles.map { (group.family, $0) } }
        #expect(styles.count == PantrixTypeRole.allCases.count)
        let weights: [Int: Font.Weight] = [500: .medium, 600: .semibold, 700: .bold]
        for (family, wanted) in styles {
            let role = try #require(PantrixTypeRole.allCases.first { "\($0)" == wanted.name })
            let style = scale[role]
            #expect(style.size.map(Double.init) == number(wanted.fontSize), "\(wanted.name)")
            #expect(style.lineHeight.map(Double.init) == number(wanted.lineHeight), "\(wanted.name)")
            #expect(style.weight == weights[wanted.fontWeight], "\(wanted.name)")
            #expect(Double(style.letterSpacing ?? 0) == number(wanted.letterSpacing) ?? 0, "\(wanted.name)")
            #expect(style.family == (family == "mono" ? .monospaced : .typeface(.standard)), "\(wanted.name)")
        }
    }

    @Test func `the library's typeface is on the device in every weight it is asked for`() throws {
        let font = try #require(PantrixTypeface.standard.fonts.first)
        #expect(FileManager.default.fileExists(atPath: font.resource.path))
        #expect(PantrixTypeface.standard.fonts.allSatisfy { $0.resource.lastPathComponent == "PlusJakartaSans.ttf" })
    }

    @Test func `a brand's families take the places they are given`() {
        let own = PantrixTypography(family: .system, headingFamily: .typeface(.standard))
        #expect([own.display, own.headline, own.title].allSatisfy { $0.family == .typeface(.standard) })
        #expect([own.callout, own.body, own.label, own.footnote, own.caption].allSatisfy { $0.family == .system })
        #expect(own.code.family == .monospaced)
        #expect(own.body.size == PantrixTypography.standard.body.size)
    }

    @Test func `a style goes over another part by part`() {
        let base = PantrixTextStyle(weight: .medium, size: 14, lineHeight: 20)
        let merged = base.merged(with: PantrixTextStyle(weight: .bold, letterSpacing: 1))
        #expect(merged == PantrixTextStyle(weight: .bold, size: 14, lineHeight: 20, letterSpacing: 1))
        #expect(base.merged(with: nil) == base)
    }

    @Test func `a role is its step of the scale it is read on`() {
        let sizes = PantrixIconSizes(xs: 11, sm: 13, md: 17, lg: 21, xl: 27)
        #expect(
            PantrixIconSizeRole.allCases.map { PantrixIconSizeSpec.role($0).resolve(on: sizes) } == [11, 13, 17, 21, 27]
        )
        #expect(PantrixIconSizeSpec.fixed(30).resolve(on: sizes) == 30)
        let own = PantrixIconSizes()
        #expect([own.xs, own.sm, own.md, own.lg, own.xl] == [12, 14, 16, 20, 24])
        let shapes = PantrixShapes()
        let steps = [shapes.xs, shapes.sm, shapes.md, shapes.lg, shapes.xl, shapes.full]
        #expect(PantrixShapeRole.allCases.map { PantrixShapeSpec.role($0).resolve(on: shapes) } == steps)
        #expect(PantrixShadowSpec.role(.none).resolve(on: PantrixShadows()) == .none)
        #expect(PantrixShadowSpec.role(.large).resolve(on: PantrixShadows()) == PantrixShadows().lg)
    }

    @Test func `nothing moves while less motion is asked for`() {
        #expect(PantrixMotion().duration(0.2) == 0.2)
        #expect(PantrixMotion(reduceMotion: true).duration(0.2) == 0)
        #expect(PantrixMotion().animation(0.2) != nil)
        #expect(PantrixMotion(reduceMotion: true).animation(0.2) == nil)
    }

    @Test func `the curves are the Compose Multiplatform library's`() throws {
        let easing = try Pinned.tokens().easing
        #expect(easing.tokens.count == PantrixEasing.allCases.count)
        for own in PantrixEasing.allCases {
            let text = try #require(easing["easing-\(own)"])
            let points = text.split { "(,) ".contains($0) }.compactMap { Double($0) }
            let wanted = UnitCurve.bezier(
                startControlPoint: UnitPoint(x: points[0], y: points[1]),
                endControlPoint: UnitPoint(x: points[2], y: points[3])
            )
            for progress in stride(from: 0.0, through: 1, by: 0.1) {
                #expect(abs(own.curve.value(at: progress) - wanted.value(at: progress)) < 0.001, "\(own)")
            }
        }
    }

    @Test func `a density scales the spacing but nothing`() {
        let scaled = PantrixSpacing().scaled(by: 2)
        #expect([scaled.none, scaled.xs, scaled.xxl] == [0, 8, 64])
    }

    @Test func `an outline is drawn inside its room and inset by its line`() {
        let room = CGRect(x: 0, y: 0, width: 100, height: 40)
        for shape in [PantrixShape.rectangle, .capsule, .rounded(8), .rounded(topLeading: 8, bottomTrailing: 30)] {
            #expect(shape.path(in: room).boundingRect == room)
            #expect(shape.inset(by: 2).path(in: room).boundingRect == room.insetBy(dx: 2, dy: 2))
        }
        #expect(!PantrixShape.capsule.path(in: room).contains(CGPoint(x: 1, y: 1)))
        #expect(PantrixShape.rectangle.path(in: room).contains(CGPoint(x: 1, y: 1)))
    }
}

struct ColorTests {
    private nonisolated static let themes: [PantrixColors] = [.light, .dark]

    private func ratio(_ one: Color, _ other: Color) -> Double { contrastRatio(of: one, on: other) }

    @Test func `black on white is 21 to 1 and a colour on itself 1`() {
        #expect(abs(ratio(.black, .white) - 21) < 0.01)
        #expect(abs(ratio(.gray, .gray) - 1) < 0.01)
        #expect(abs(ratio(.white, .black) - ratio(.black, .white)) < 0.01)
        let half = Color(hex: 0x808080)
        #expect(abs(ratio(.black.opacity(0.5), .white) - ratio(half, .white)) < 0.05, "as it is drawn")
        #expect(abs(ratio(.clear, .white) - 1) < 0.01)
    }

    @Test(arguments: themes)
    func `every pair of the theme reads`(_ colors: PantrixColors) {
        let grounds = [colors.background, colors.surface]
        for role in colors.roles {
            #expect(ratio(role.onColor, role.color) >= 4.5)
            #expect(ratio(role.onContainer, role.container) >= 4.5)
            #expect(grounds.allSatisfy { ratio(role.color, $0) >= 4.5 })
        }
        for ground in grounds {
            #expect(
                [colors.onSurface, colors.textPrimary, colors.textSecondary].allSatisfy { ratio($0, ground) >= 4.5 }
            )
            #expect([colors.borderStrong, colors.focusRing].allSatisfy { ratio($0, ground) >= 3 })
            #expect(colors.chart.allSatisfy { ratio($0, ground) >= 3 })
            let lines = [colors.divider, colors.border, colors.borderHover, colors.borderStrong].map {
                ratio($0, ground)
            }
            #expect(lines == lines.sorted(), "from a divider up to a control's mark")
        }
    }

    @Test func `a chart of more series than colours starts again at the first`() {
        var colors = PantrixColors.light
        #expect(colors.chartColor(10) == colors.chart[0])
        #expect(colors.chartColor(32) == colors.chart[2])
        colors.chart = [.red, .blue]
        #expect((0...2).map(colors.chartColor) == [.red, .blue, .red])
    }

    @Test(arguments: themes)
    func `a role's fill and its container have the role's content colour`(_ colors: PantrixColors) {
        for role in colors.roles {
            #expect(colors.contentColor(for: role.color) == role.onColor)
            #expect(colors.contentColor(for: role.container) == role.onContainer)
        }
        #expect(colors.contentColor(for: colors.background) == nil)
        #expect(colors.contentColor(for: colors.surface) == nil)
        #expect(colors.contentColor(for: colors.onSurface) == colors.textInverse)
        #expect(colors.contentColor(for: Color(hex: 0xFF00FF)) == nil)
    }

    @Test(arguments: themes)
    func `what stands on a fill a component is given`(_ colors: PantrixColors) {
        let usual = Color(hex: 0x5D4037)
        let otherwise = Color(hex: 0xC2185B)
        func on(_ given: Color?, usual: Color) -> Color {
            colors.contentColor(on: given, usual: usual, otherwise: otherwise)
        }
        #expect(on(colors.primary.color, usual: usual) == colors.primary.onColor)
        #expect(on(colors.surface, usual: usual) == colors.textPrimary)
        #expect(on(Color(hex: 0x6A1B9A), usual: usual) == otherwise, "a fill no role has")
        #expect(on(nil, usual: usual) == otherwise)
        #expect(on(colors.surface, usual: colors.surface) == otherwise, "the fill it has anyway")
    }
}

struct IconTests {
    @Test func `every icon draws inside its grid`() {
        let room = CGRect(x: 0, y: 0, width: 24, height: 24)
        let icons = PantrixVector.all
        #expect(Set(icons.map(\.name)).count == icons.count)
        for icon in icons {
            let drawn = icon.path(in: room).boundingRect
            #expect(!drawn.isEmpty, "\(icon.name)")
            #expect(room.insetBy(dx: -0.01, dy: -0.01).contains(drawn), "\(icon.name)")
            let larger = icon.path(in: CGRect(x: 0, y: 0, width: 48, height: 48)).boundingRect
            #expect(abs(larger.width - drawn.width * 2) < 0.01, "\(icon.name)")
        }
    }

    @Test func `a filled icon has the outline of the one it stands for, and a hole where that one has a mark`() throws {
        let pairs: [(PantrixVector, PantrixVector)] = [
            (.home, .homeFilled), (.bell, .bellFilled), (.grid, .gridFilled), (.inbox, .inboxFilled),
            (.star, .starFilled), (.folder, .folderFilled), (.person, .personFilled), (.calendar, .calendarFilled),
            (.settings, .settingsFilled)
        ]
        for (line, filled) in pairs {
            let inks = try [line, filled].map { icon in
                try #require(
                    Ink { icon.path(in: CGRect(x: 2, y: 2, width: 96, height: 96)).frame(width: 100, height: 100) }
                )
            }
            let (outline, solid) = (inks[0].bounds, inks[1].bounds)
            for (one, other) in [
                (outline.minX, solid.minX), (outline.minY, solid.minY), (outline.maxX, solid.maxX),
                (outline.maxY, solid.maxY)
            ] { #expect(abs(one - other) <= 8, "\(filled.name): \(outline) \(solid)") }
            func share(_ ink: Ink) -> Int {
                (0..<ink.height).reduce(0) { sum, y in sum + (0..<ink.width).count { ink.isDark($0, y) } }
            }
            #expect(share(inks[1]) > share(inks[0]), "\(filled.name) is filled")
            #expect(share(inks[1]) < Int(solid.width * solid.height), "\(filled.name) is no block")
        }
    }
}

struct TextStyleTests {
    private func size(
        _ text: String,
        _ style: PantrixTextStyle,
        _ typeSize: DynamicTypeSize = .large
    ) throws -> CGSize {
        let renderer = ImageRenderer(
            content: Text(verbatim: text).pantrixTextStyle(style).environment(\.dynamicTypeSize, typeSize)
        )
        renderer.scale = 3
        return try #require(renderer.uiImage).size
    }

    @Test(arguments: PantrixTypeRole.allCases)
    func `lines stand as far from each other as their role says, and one is as tall as its letters`(
        _ role: PantrixTypeRole
    ) throws {
        let style = PantrixTypography.standard[role]
        let wanted = try #require(style.lineHeight)
        let natural = style.resolved(for: .large).naturalLineHeight
        // SwiftUI gives a text whole pixels.
        #expect(abs(try size("Ag", style).height - natural) < 0.5)
        #expect(abs(try size("Ag\nAg\nAg", style).height - natural - wanted * 2) < 0.7)
    }

    @Test func `a text grows with the reader's type size`() throws {
        let body = PantrixTypography.standard.body
        #expect(try size("Ag", body, .accessibility3).height > size("Ag", body).height * 1.8)
        #expect(DynamicTypeSize.large.scale == 1)
        #expect(DynamicTypeSize.xSmall.scale < 1)
    }

    @Test func `the first text in a typeface reads all its files, for a bold part that asks for none`() throws {
        let fonts = URL(filePath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().appending(path: "Demo/PantrixDemo/Fonts")
        let brand = PantrixTypeface(fonts: [
            PantrixFont(resource: fonts.appending(path: "Poppins-Regular.ttf")),
            PantrixFont(resource: fonts.appending(path: "Poppins-Bold.ttf"), weight: .bold)
        ])
        #expect(UIFont(name: "Poppins-Bold", size: 12) == nil)
        _ = PantrixFontFamily.typeface(brand).font(size: 12, weight: .regular, isItalic: false)
        #expect(UIFont(name: "Poppins-Bold", size: 12) != nil)
    }

    @Test func `a style gives its font at a reader's type size`() {
        let style = PantrixTypography.standard.code
        #expect(style.font(for: .large) == style.resolved(for: .large).font)
        #expect(style.font(for: .accessibility3) != style.font(for: .large))
    }

    @Test func `a text is set in the library's typeface, in the weight it is asked for`() throws {
        let family = PantrixFontFamily.typeface(.standard)
        #expect(family.uiFont(size: 16, weight: .medium, isItalic: false).familyName == "Plus Jakarta Sans")
        let body = PantrixTypography.standard.body
        let widths = try [Font.Weight.light, .medium, .heavy].map {
            try size("Hamburgefonts", body.merged(with: PantrixTextStyle(weight: $0))).width
        }
        #expect(widths == widths.sorted() && Set(widths).count == 3, "the heavier the wider: \(widths)")
        let system = try size("Hamburgefonts", body.merged(with: PantrixTextStyle(family: .system))).width
        #expect(system != widths[1])
    }

    @Test(arguments: [Font.Weight.regular, .medium, .bold])
    func `a text is measured in the weight it is drawn in`(_ weight: Font.Weight) throws {
        let style = PantrixTypography.standard.body.merged(with: PantrixTextStyle(weight: weight, letterSpacing: 0))
        let text = "TR33 0006 1005 1978 6457 8413 26"
        let measured = (text as NSString).size(withAttributes: [.font: style.uiFont(for: .large)]).width
        #expect(abs(try size(text, style).width - measured) < 0.7)
    }

    @Test(arguments: [PantrixFontFamily.system, .monospaced, .typeface(.standard)], [Font.Weight.regular, .bold])
    func `a slanted text leans in UIKit too, and is as wide as SwiftUI draws it`(
        _ family: PantrixFontFamily,
        _ weight: Font.Weight
    ) throws {
        let style = PantrixTextStyle(family: family, weight: weight, size: 16, letterSpacing: 0, isItalic: true)
        let font = style.uiFont(for: .large)
        #expect(font.fontDescriptor.symbolicTraits.contains(.traitItalic) || CTFontGetMatrix(font).c > 0)
        #expect(font.familyName == family.uiFont(size: 16, weight: weight, isItalic: false).familyName)
        let text = "// Says hello, 12 times"
        let measured = (text as NSString).size(withAttributes: [.font: font]).width
        #expect(abs(try size(text, style).width - measured) < 0.7)
    }

    @Test func `letters stand apart as the style says`() throws {
        let body = PantrixTypography.standard.body
        let wide = try size("Total", body.merged(with: PantrixTextStyle(letterSpacing: 2))).width
        #expect(abs(wide - (try size("Total", body).width) - 10) < 1)
    }
}
