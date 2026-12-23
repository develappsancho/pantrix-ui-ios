import PantrixFoundation
import SwiftUI

/// Where a `PantrixScaffold` stands its navigation.
public enum PantrixScaffoldNavigationPlacement: CaseIterable, Hashable, Sendable {
    /// Along the bottom: a `PantrixNavigationBar`.
    case bottom
    /// Along the leading edge: a `PantrixNavigationRail` or a `PantrixSidebar`.
    case start
    /// In the column a folding iPhone's outer screen keeps for bars: a `PantrixNavigationBar` that runs upright.
    case verticalBar
}

/// `PantrixScaffold`'s geometry.
public struct PantrixScaffoldStyle: PantrixStyleKey {
    /// From how wide a scaffold on its navigation stands along its leading edge.
    public var sideNavigationMinWidth: CGFloat?

    /// A style that sets `sideNavigationMinWidth`, where it is given one.
    public init(sideNavigationMinWidth: CGFloat? = nil) { self.sideNavigationMinWidth = sideNavigationMinWidth }

    public static let name = "scaffold"

    public static let preset = PantrixScaffoldStyle(sideNavigationMinWidth: 600)

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixScaffoldStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixScaffoldStyle(sideNavigationMinWidth: overrides.dimension("scaffold.sideNavigationMinWidth"))
    }

    public func merged(with other: PantrixScaffoldStyle?) -> PantrixScaffoldStyle {
        PantrixScaffoldStyle(sideNavigationMinWidth: other?.sideNavigationMinWidth ?? sideNavigationMinWidth)
    }

    /// The style itself: the width navigation moves at is no air.
    public func scaled(by scale: CGFloat) -> PantrixScaffoldStyle { self }
}
