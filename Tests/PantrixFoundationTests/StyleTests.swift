import CoreGraphics
import Testing

@testable import PantrixFoundation

/// A component's style, as every component has one.
private struct ProbeStyle: PantrixStyleKey {
    var height: CGFloat?
    var padding: CGFloat?
    var shape: PantrixShapeSpec?

    static var name: String { "probe" }
    static var preset: ProbeStyle { ProbeStyle(height: 40, padding: 10, shape: .medium) }

    static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> ProbeStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return ProbeStyle(height: overrides.dimension("probe.height"), shape: overrides.shape("probe.shape"))
    }

    func merged(with other: ProbeStyle?) -> ProbeStyle {
        ProbeStyle(
            height: other?.height ?? height,
            padding: other?.padding ?? padding,
            shape: other?.shape ?? shape
        )
    }

    func scaled(by scale: CGFloat) -> ProbeStyle {
        ProbeStyle(height: height.map { $0 * scale }, padding: padding.map { $0 * scale }, shape: shape)
    }
}

private struct OtherStyle: PantrixStyleKey {
    var gap: CGFloat?

    static var name: String { "other" }
    static var preset: OtherStyle { OtherStyle(gap: 4) }
    func merged(with other: OtherStyle?) -> OtherStyle { OtherStyle(gap: other?.gap ?? gap) }
    func scaled(by scale: CGFloat) -> OtherStyle { OtherStyle(gap: gap.map { $0 * scale }) }
}

struct StyleTests {
    @Test func `a style is the preset, the brand's changes and the theme's over it, then the density`() {
        #expect(ProbeStyle.resolve() == .preset)
        let brand = PantrixComponentTokenOverrides(shapes: ["probe.shape": .full], dimensions: ["probe.height": 48])
        #expect(ProbeStyle.resolve(componentOverrides: brand) == ProbeStyle(height: 48, padding: 10, shape: .full))
        let styles = PantrixStyles(ProbeStyle(height: 60), OtherStyle(gap: 1))
        #expect(
            ProbeStyle.resolve(componentOverrides: brand, styles: styles)
                == ProbeStyle(height: 60, padding: 10, shape: .full)
        )
        #expect(ProbeStyle.resolve(styles: styles, density: .compact).height == 60 * PantrixDensity.compact.scale)
    }

    @Test func `styles are added over others of the same component`() {
        let outer = PantrixStyles(ProbeStyle(height: 60, padding: 2), OtherStyle(gap: 1))
        let both = outer + PantrixStyles(ProbeStyle(height: 70))
        #expect(both.override(for: ProbeStyle.self) == ProbeStyle(height: 70, padding: 2))
        #expect(both.override(for: OtherStyle.self) == OtherStyle(gap: 1))
        #expect(PantrixStyles.none.override(for: ProbeStyle.self) == nil)
        #expect(outer + .none == outer)
        #expect(outer != both)
        #expect(PantrixStyles(ProbeStyle(height: 60, padding: 2), OtherStyle(gap: 1)) == outer)
    }

    @Test func `a brand's paths are its component's alone`() {
        let brand = PantrixComponentTokenOverrides(dimensions: ["icon.size": 22, "probe.height": 48])
        #expect(brand.hasOverrides(for: "icon"))
        #expect(!brand.hasOverrides(for: "ico"))
        #expect(brand.iconSize("icon.size") == .fixed(22))
        #expect(brand.iconSize("tag.iconSize") == nil)
    }

    @Test func `a brand says yes and no and how long by their paths`() {
        let brand = PantrixComponentTokenOverrides(flags: ["card.hairline": false], millis: ["tooltip.rest": 200])
        #expect(brand.flag("card.hairline") == false)
        #expect(brand.flag("card.other") == nil)
        #expect(brand.millis("tooltip.rest") == 200)
        #expect(brand.hasOverrides(for: "card") && brand.hasOverrides(for: "tooltip"))
        #expect(!brand.hasOverrides(for: "chip"))
    }

    @Test func `one instance's style goes over all others`() {
        var values = PantrixThemeValues.Values()
        values.styles = PantrixStyles(ProbeStyle(height: 60, padding: 2))
        let theme = PantrixThemeValues(values)
        #expect(theme.style(ProbeStyle.self).height == 60)
        #expect(
            theme.style(ProbeStyle.self, override: ProbeStyle(height: 20))
                == ProbeStyle(height: 20, padding: 2, shape: .medium)
        )
    }
}
