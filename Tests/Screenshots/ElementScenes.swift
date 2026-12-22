import PantrixFoundation
import SwiftUI

@testable import PantrixComponents

extension Scene {
    nonisolated static var elements: [Scene] {
        [
            Scene("PantrixButton") { ButtonScene() },
            Scene("PantrixIconButton") { IconButtonScene() },
            Scene("PantrixText") { TextScene() },
            Scene("PantrixAutoText") { AutoTextScene() },
            Scene("PantrixIcon") { IconScene() },
            Scene("PantrixImage") { ImageScene() },
            Scene("PantrixAvatar") { AvatarScene() },
            Scene("PantrixKeycaps", differs: "iOS has no keys of Windows to draw") { KeycapsScene() },
            Scene("PantrixBadge") { BadgeScene() },
            Scene("PantrixBadgedBox") { BadgedBoxScene() },
            Scene("PantrixChip") { ChipScene() },
            Scene("PantrixSegmentButton") { SegmentButtonScene() },
            Scene("PantrixButtonGroup") { ButtonGroupScene() },
            Scene("PantrixLink") { LinkScene() },
            Scene("PantrixDivider") { DividerScene() },
            Scene("PantrixSpinner") { SpinnerScene() },
            Scene("PantrixSkeleton") { SkeletonScene() },
            Scene("PantrixSkeletonText") { SkeletonTextScene() },
            Scene("PantrixSurface") { SurfaceScene() },
            Scene("PantrixFileDrop") { FileDropScene() },
            Scene("PantrixProgressCircle") { ProgressCircleScene() },
            Scene("PantrixCheckbox") { CheckboxScene() },
            Scene("PantrixRadioButton") { RadioButtonScene() },
            Scene("PantrixRadioGroup") { RadioGroupScene() },
            Scene("PantrixSwitchButton") { SwitchButtonScene() }
        ]
    }
}

private struct ButtonScene: View {
    var body: some View {
        SceneFrame { theme in
            ForEach(PantrixButtonVariant.allCases, id: \.self) { variant in
                HStack(spacing: theme.spacing.sm) {
                    PantrixButton("\(variant)".capitalized, variant: variant) {}
                    PantrixButton("Disabled", variant: variant) {}.disabled(true)
                }
            }
        }
    }
}

private struct IconButtonScene: View {
    var body: some View {
        SceneFrame { theme in
            HStack(spacing: theme.spacing.xs) {
                ForEach(PantrixButtonVariant.allCases, id: \.self) { variant in
                    PantrixIconButton(.close, accessibilityLabel: "\(variant)", variant: variant) {}
                }
            }
            HStack(spacing: theme.spacing.xs) {
                ForEach(PantrixButtonSize.allCases, id: \.self) { size in
                    PantrixIconButton(.check, accessibilityLabel: "\(size)", variant: .soft, size: size) {}
                }
            }
            HStack(spacing: theme.spacing.xs) {
                ForEach(PantrixButtonVariant.allCases, id: \.self) { variant in
                    PantrixIconButton(.plus, accessibilityLabel: "Disabled", variant: variant) {}.disabled(true)
                }
            }
        }
    }
}

private struct TextScene: View {
    var body: some View {
        SceneFrame { theme in
            let type = theme.typography
            let roles: [(String, PantrixTextStyle)] = [
                ("Display", type.display), ("Headline", type.headline), ("Title", type.title),
                ("Callout", type.callout), ("Body", type.body), ("Label", type.label), ("Footnote", type.footnote),
                ("Caption", type.caption), ("Code", type.code)
            ]
            ForEach(roles, id: \.0) { PantrixText($0.0, style: $0.1) }
            PantrixText("Supporting text in the secondary colour", color: theme.colors.textSecondary)
            PantrixText("A line too long for its width ends in an ellipsis instead of wrapping", maxLines: 1)
            PantrixText("A section heading", style: type.title, role: .heading(level: 2))
        }
    }
}

/// Words long enough to run on to more lines than one.
private let note =
    "Mathematician, and the author of the first program written for a machine: a way to compute the numbers of "
    + "Bernoulli on the engine that Charles Babbage designed and never finished building."

private struct AutoTextScene: View {
    var body: some View {
        SceneFrame { theme in
            let type = theme.typography
            PantrixAutoText("1.250,00 TL", style: type.display)
            PantrixAutoText("1.250.000.000.000,00 TL", style: type.display)
            PantrixText("1.250.000.000.000,00 TL", style: type.display, maxLines: 1)
            PantrixAutoText(
                "A line too long for the smallest size ends in an ellipsis, as any text does",
                style: type.headline
            )
            PantrixAutoText(
                "The first program written for a machine that was never built",
                style: type.headline,
                minFontSize: type.body.size,
                maxLines: 2,
                role: .heading(level: 2)
            )
            PantrixAutoText(note, style: type.title, textAlign: .center, maxLines: .max)
                .frame(maxWidth: .infinity, alignment: .top)
                .frame(height: 96, alignment: .top)
                .background(theme.colors.neutral.container)
        }
    }
}

private struct IconScene: View {
    private static let icons: [PantrixVector] = [
        .check, .close, .plus, .minus, .menu, .moreHorizontal, .search, .refresh, .chevronDown, .chevronBack,
        .chevronForward, .firstPage, .lastPage, .arrowBack, .arrowForward, .zoomIn, .zoomOut, .calendar, .clock, .info,
        .success, .warning, .error, .inbox, .star, .folder, .person, .eye, .eyeOff, .pause, .play, .copy, .download,
        .upload, .file, .image, .externalLink, .fitScreen, .chevronUp, .code, .settings, .sun, .moon, .clipboard,
        .history, .delete, .share
    ]

    var body: some View {
        SceneFrame { theme in
            ForEach(Array(stride(from: 0, to: Self.icons.count, by: 8)), id: \.self) { start in
                HStack(spacing: theme.spacing.md) {
                    ForEach(Self.icons[start..<min(start + 8, Self.icons.count)], id: \.self) { PantrixIcon($0) }
                }
            }
            HStack(spacing: theme.spacing.md) {
                let colors = theme.colors
                ForEach([colors.primary, colors.success, colors.warning, colors.danger], id: \.self) { role in
                    PantrixIcon(.star, tint: role.color)
                }
            }
        }
    }
}

/// A picture of eight times eight cells, one light and the next dark.
private func checkerboard(dark: Color, light: Color) -> Image {
    let cells = 8
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    let size = CGSize(width: cells, height: cells)
    return Image(
        uiImage: UIGraphicsImageRenderer(size: size, format: format).image { context in
            for x in 0..<cells {
                for y in 0..<cells {
                    UIColor((x + y).isMultiple(of: 2) ? dark : light).setFill()
                    context.fill(CGRect(x: x, y: y, width: 1, height: 1))
                }
            }
        }
    )
}

private struct Gradient: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        LinearGradient(
            colors: [theme.colors.primary.color, theme.colors.danger.color],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

private struct ImageScene: View {
    var body: some View {
        SceneFrame { theme in
            let primary = theme.colors.primary.color
            HStack(spacing: theme.spacing.md) {
                PantrixImage(.star, tint: .black).frame(width: 48, height: 48)
                PantrixImage(.star, tint: primary).frame(width: 48, height: 48)
                PantrixImage(.star, tint: primary, alpha: 0.5).frame(width: 48, height: 48)
            }
            HStack(spacing: theme.spacing.md) {
                Gradient().frame(width: 120, height: 72)
                PantrixImage(
                    checkerboard(dark: theme.colors.textPrimary, light: theme.colors.divider),
                    contentMode: .fill,
                    interpolation: .none
                )
                .frame(width: 72, height: 72)
            }
        }
    }
}

private struct AvatarScene: View {
    var body: some View {
        SceneFrame { theme in
            HStack(spacing: theme.spacing.sm) {
                ForEach(Array(zip(PantrixAvatarTone.allCases, ["AL", "GH", "KJ", "MR", "ŞÖ", "WY"])), id: \.0) {
                    PantrixAvatar(accessibilityLabel: nil, initials: $0.1, tone: $0.0)
                }
            }
            HStack(spacing: theme.spacing.sm) {
                PantrixAvatar(accessibilityLabel: nil, icon: .person)
                PantrixAvatar(accessibilityLabel: nil, icon: .folder, tone: .primary)
                PantrixAvatar(accessibilityLabel: nil)
                PantrixAvatar(accessibilityLabel: nil, initials: "AL") { Gradient() }
                PantrixAvatar(accessibilityLabel: nil, initials: "AL") {
                    PantrixImage(
                        checkerboard(dark: theme.colors.textPrimary, light: theme.colors.divider),
                        contentMode: .fill,
                        interpolation: .none
                    )
                }
                PantrixAvatar(accessibilityLabel: nil, initials: "ik")
            }
            HStack(spacing: theme.spacing.sm) {
                ForEach([24, 32, 40, 56, 72], id: \.self) { size in
                    PantrixAvatar(accessibilityLabel: nil, initials: "GH", tone: .primary, size: CGFloat(size))
                }
            }
            HStack(spacing: theme.spacing.sm) {
                let rounded = PantrixAvatarStyle(shape: .medium)
                PantrixAvatar(accessibilityLabel: nil, initials: "AL", style: rounded)
                PantrixAvatar(accessibilityLabel: nil, icon: .star, tone: .info, style: rounded)
                PantrixAvatar(accessibilityLabel: nil, style: rounded) { Gradient() }
            }
            HStack(spacing: theme.spacing.md) {
                PantrixAvatar(accessibilityLabel: nil, initials: "AL")
                VStack(alignment: .leading, spacing: 0) {
                    PantrixText("Ada Lovelace", style: theme.typography.label)
                    PantrixText(
                        "Mathematician",
                        style: theme.typography.footnote,
                        color: theme.colors.textSecondary
                    )
                }
            }
        }
    }
}

private struct KeycapsScene: View {
    var body: some View {
        SceneFrame { theme in
            HStack(spacing: theme.spacing.sm) {
                PantrixKeycaps(shortcut: PantrixShortcut("k", command: true))
                PantrixKeycaps(shortcut: PantrixShortcut("c", command: true, shift: true))
                PantrixKeycaps(shortcut: PantrixShortcut("f", command: true, shift: true, alt: true))
            }
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                PantrixText("or press ")
                PantrixKeycaps(shortcut: PantrixShortcut("v", command: true), size: .small)
                PantrixText(" anywhere")
            }
        }
    }
}

private let largeBadge = PantrixBadgeStyle(dotSize: 12, height: 24, minWidth: 24, horizontalPadding: 6)

private struct BadgeScene: View {
    var body: some View {
        SceneFrame { theme in
            HStack(spacing: theme.spacing.sm) {
                PantrixBadge()
                ForEach([0, 1, 7, 12, 88, 99, 100], id: \.self) { PantrixBadge(count: $0) }
            }
            HStack(spacing: theme.spacing.sm) {
                ForEach(PantrixBadgeTone.allCases, id: \.self) { PantrixBadge(count: 3, tone: $0) }
                ForEach(PantrixBadgeTone.allCases, id: \.self) { PantrixBadge(tone: $0) }
            }
            HStack(spacing: theme.spacing.sm) {
                PantrixBadge(count: 1200, maxCount: 9)
                PantrixBadge(count: 1200, maxCount: 999)
                PantrixBadge(count: 3, style: largeBadge)
                PantrixBadge(count: 1200, style: largeBadge)
                PantrixBadge(style: largeBadge)
            }
        }
    }
}

private struct BadgedBoxScene: View {
    var body: some View {
        SceneFrame { theme in
            HStack(alignment: .top, spacing: theme.spacing.xl) {
                PantrixBadgedBox {
                    inbox
                } badge: {
                    PantrixBadge()
                }
                PantrixBadgedBox {
                    inbox
                } badge: {
                    PantrixBadge(count: 3)
                }
                PantrixBadgedBox(alignment: .topLeading) {
                    inbox
                } badge: {
                    PantrixBadge(count: 3)
                }
                PantrixBadgedBox(alignment: .bottomTrailing) {
                    inbox
                } badge: {
                    PantrixBadge(tone: .primary)
                }
                PantrixBadgedBox {
                    inbox
                } badge: {
                    PantrixBadge(count: 1200)
                }
            }
            .padding(.top, theme.spacing.sm)
            HStack(alignment: .top, spacing: theme.spacing.xl) {
                PantrixBadgedBox(overlap: .circular) {
                    PantrixAvatar(accessibilityLabel: nil, initials: "AL")
                } badge: {
                    PantrixBadge(count: 3)
                }
                PantrixBadgedBox(alignment: .bottomTrailing, overlap: .circular) {
                    PantrixAvatar(accessibilityLabel: nil, initials: "GH", tone: .primary)
                } badge: {
                    PantrixBadge(tone: .success, style: largeBadge)
                }
                PantrixBadgedBox(overlap: .circular) {
                    PantrixAvatar(accessibilityLabel: nil, icon: .person)
                } badge: {
                    PantrixBadge(count: 1200)
                }
                PantrixBadgedBox {
                    PantrixAvatar(accessibilityLabel: nil, initials: "PX", style: .init(shape: .medium))
                } badge: {
                    PantrixBadge(count: 3)
                }
            }
            .padding(.top, theme.spacing.sm)
            HStack(alignment: .firstTextBaseline, spacing: theme.spacing.sm) {
                PantrixText("Inbox", style: theme.typography.title)
                PantrixBadgedBox {
                    PantrixText("new", style: theme.typography.footnote)
                } badge: {
                    PantrixBadge()
                }
            }
        }
    }

    private var inbox: some View { PantrixIcon(.inbox) }
}

private struct ChipScene: View {
    var body: some View {
        SceneFrame { theme in
            HStack(spacing: theme.spacing.sm) {
                PantrixChip("Share", action: {})
                PantrixChip("Calendar", leadingIcon: .calendar, action: {})
                PantrixChip("Disabled", action: {}).disabled(true)
            }
            HStack(spacing: theme.spacing.sm) {
                PantrixChip("In stock", selected: .constant(false))
                PantrixChip("On sale", selected: .constant(true))
                PantrixChip("Starred", selected: .constant(false), leadingIcon: .star)
            }
            HStack(spacing: theme.spacing.sm) {
                PantrixChip("Off", selected: .constant(false)).disabled(true)
                PantrixChip("On", selected: .constant(true)).disabled(true)
                PantrixChip("Swift", onRemove: {}).disabled(true)
            }
            HStack(spacing: theme.spacing.sm) {
                PantrixChip("Kotlin", onRemove: {})
                PantrixChip("Ada Lovelace", leadingIcon: .person, action: {}, onRemove: {})
            }
            PantrixChip(
                "The reports of the third quarter, as they were sent to the board",
                leadingIcon: .folder,
                onRemove: {}
            )
        }
    }
}

private struct SegmentButtonScene: View {
    private let sorts: [PantrixSegmentOption<String>] = [
        .init(value: "newest", label: "Newest"), .init(value: "cheapest", label: "Cheapest"),
        .init(value: "nearest", label: "Nearest")
    ]

    var body: some View {
        SceneFrame { _ in
            PantrixSegmentButton(options: sorts, selected: .constant("cheapest"))
            PantrixSegmentButton(
                options: [
                    .init(value: "list", label: "List", icon: .menu),
                    .init(value: "search", label: "Search", icon: .search)
                ],
                selected: .constant("list")
            )
            PantrixSegmentButton(
                options: ["Day", "Week", "Month", "Year"].map { .init(value: $0, label: $0) },
                selected: .constant("Week"),
                fullWidth: false
            )
            PantrixSegmentButton(
                options: Array(sorts.dropLast()) + [.init(value: "nearest", label: "Nearest", enabled: false)],
                selected: .constant("newest")
            )
            PantrixSegmentButton(options: sorts, selected: .constant("nearest")).disabled(true)
            PantrixSegmentButton(options: sorts, selected: .constant(String?.none))
        }
    }
}

private struct ButtonGroupScene: View {
    private let clipboard: [PantrixGroupButton] = [
        .init("Copy", icon: .folder) {}, .init("Paste") {}, .init(icon: .moreHorizontal, accessibilityLabel: "More") {}
    ]
    private let record: [PantrixGroupButton] = [
        .init("Rename") {}, .init("Archive", enabled: false) {}, .init("Delete", variant: .destructive) {}
    ]
    private let footer: [PantrixGroupButton] = [.init("Cancel") {}, .init("Delete", variant: .destructive) {}]

    var body: some View {
        SceneFrame { theme in
            PantrixButtonGroup(buttons: clipboard)
            PantrixButtonGroup(buttons: clipboard, variant: .solid)
            PantrixButtonGroup(buttons: clipboard, variant: .soft)
            PantrixButtonGroup(buttons: record, variant: .text)
            PantrixButtonGroup(buttons: clipboard).disabled(true)
            PantrixButtonGroup(buttons: clipboard, colors: theme.colors.success.buttonColors(.outline))
            PantrixButtonGroup(buttons: record, orientation: .vertical)
            PantrixButtonGroup(buttons: footer, attached: false, equalWidth: true)
        }
    }
}

private struct LinkScene: View {
    var body: some View {
        SceneFrame { theme in
            PantrixLink("Forgot your password?") {}
            if let address = URL(string: "https://example.com/privacy") {
                PantrixLink("Privacy policy", url: address, style: theme.typography.footnote)
            }
            PantrixLink("Not available yet") {}.disabled(true)
            PantrixLink("Terms") {}
        }
    }
}

private struct DividerScene: View {
    var body: some View {
        SceneFrame { theme in
            PantrixText("Profile")
            PantrixDivider()
            PantrixText("Security")
            PantrixDivider(startIndent: theme.spacing.xl)
            ForEach(PantrixDividerAlign.allCases, id: \.self) { align in
                PantrixDivider(label: "\(align)".capitalized, align: align)
            }
            PantrixDivider(color: theme.colors.primary.color, thickness: 2)
            HStack(spacing: theme.spacing.sm) {
                PantrixText("Bold")
                PantrixVerticalDivider()
                PantrixText("Italic")
                PantrixVerticalDivider()
                PantrixText("Link")
            }
            .frame(height: theme.spacing.xl)
        }
    }
}

private struct SpinnerScene: View {
    var body: some View {
        SceneFrame { theme in
            HStack(spacing: theme.spacing.lg) {
                PantrixSpinner()
                PantrixSpinner(size: theme.spacing.xl)
                PantrixSpinner(size: theme.spacing.xxl)
                PantrixSpinner(color: theme.colors.success.color)
                PantrixSurface(color: theme.colors.primary.color, shape: theme.shapes.full) {
                    PantrixSpinner().padding(theme.spacing.sm)
                }
            }
        }
    }
}

private struct SkeletonScene: View {
    var body: some View {
        SceneFrame { theme in
            HStack(spacing: theme.spacing.md) {
                PantrixSkeleton(shape: theme.shapes.full).frame(width: theme.spacing.xxl, height: theme.spacing.xxl)
                PantrixSkeleton().frame(height: theme.spacing.md)
            }
            PantrixSkeleton(shape: theme.shapes.md).frame(height: 96)
        }
    }
}

private struct SkeletonTextScene: View {
    var body: some View {
        SceneFrame { theme in
            PantrixSkeletonText(lines: 3)
            PantrixSkeletonText(lines: 2, lineHeight: theme.spacing.sm)
        }
    }
}

private struct SurfaceScene: View {
    var body: some View {
        SceneFrame { theme in
            PantrixSurface(color: theme.colors.primary.container) { words("Tinted", theme) }
            PantrixSurface(shape: theme.shapes.lg, border: theme.colors.divider) { words("Outlined", theme) }
            PantrixSurface(elevation: 6) { words("Raised", theme) }
            PantrixSurface(color: theme.colors.danger.color, shape: theme.shapes.full) {
                PantrixText("Filled").padding(.horizontal, theme.spacing.lg).padding(.vertical, theme.spacing.sm)
            }
        }
    }

    private func words(_ text: String, _ theme: PantrixThemeValues) -> some View {
        PantrixText(text).padding(theme.spacing.lg).frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct FileDropScene: View {
    var body: some View {
        SceneFrame { _ in
            PantrixFileDrop(supportingText: "PDF or a picture, up to 10 MB") { _ in }
            PantrixFileDrop(isOver: true)
            PantrixFileDrop(supportingText: "This kind is not taken: notes.txt", error: true) { _ in }
            PantrixFileItem(name: "Quarterly report for the board 2026.pdf", size: 1_250_000, progress: 0.4) {}
            PantrixFileItem(name: "Scan.png", size: 12_400_000, error: "Larger than 10 MB") {}
        }
    }
}

private struct ProgressCircleScene: View {
    var body: some View {
        SceneFrame { theme in
            HStack(spacing: theme.spacing.md) {
                ForEach([0, 25, 75, 100], id: \.self) { PantrixProgressCircle(value: $0) }
            }
            HStack(spacing: theme.spacing.md) {
                PantrixProgressCircle(value: 3, max: 8, style: .init(size: 32, strokeWidth: 4))
                PantrixProgressCircle(value: 3, max: 8)
                PantrixProgressCircle(value: 3, max: 8, style: .init(size: 96, strokeWidth: 10)) {
                    PantrixText("3/8", style: theme.typography.title)
                }
            }
            HStack(spacing: theme.spacing.md) {
                let colors = theme.colors
                PantrixProgressCircle(value: 35, color: colors.success.color)
                PantrixProgressCircle(value: 80, color: colors.warning.color, trackColor: colors.divider)
                PantrixProgressCircle(value: 97, color: colors.danger.color)
                PantrixSurface(color: colors.primary.color) {
                    PantrixProgressCircle(value: 60).padding(theme.spacing.sm)
                }
            }
        }
    }
}

/// A label that runs on to a second line.
private let longLabel = "A label long enough to run on to a second line of the frame it is in"

private struct CheckboxScene: View {
    var body: some View {
        SceneFrame { theme in
            HStack(spacing: theme.spacing.sm) {
                ForEach([PantrixCheckboxState.on, .off, .indeterminate], id: \.self) { state in
                    PantrixTriStateCheckbox(state: state, accessibilityLabel: "\(state)") {}
                }
                PantrixCheckbox(checked: .constant(true), error: true, accessibilityLabel: "Error")
                PantrixCheckbox(checked: .constant(true), accessibilityLabel: "Disabled").disabled(true)
            }
            PantrixCheckbox(checked: .constant(false), label: "Not checked")
            PantrixCheckbox(
                checked: .constant(true),
                label: "Checked",
                supportingText: "With a line of help under its label"
            )
            PantrixTriStateCheckbox(state: .indeterminate, label: "Some of the rows") {}
            PantrixCheckbox(checked: .constant(true), label: longLabel)
            PantrixCheckbox(
                checked: .constant(false),
                label: "I accept the terms",
                supportingText: "Accept the terms to go on",
                error: true
            )
            PantrixCheckbox(checked: .constant(false), label: "Disabled").disabled(true)
            PantrixCheckbox(
                checked: .constant(true),
                label: "Disabled and checked",
                supportingText: "Its help is disabled with it"
            )
            .disabled(true)
        }
    }
}

private struct RadioButtonScene: View {
    var body: some View {
        SceneFrame { theme in
            HStack(spacing: theme.spacing.sm) {
                PantrixRadioButton(selected: false, accessibilityLabel: "Not selected") {}
                PantrixRadioButton(selected: true, accessibilityLabel: "Selected") {}
                PantrixRadioButton(selected: true, error: true, accessibilityLabel: "Error") {}
                PantrixRadioButton(selected: false, accessibilityLabel: "Disabled") {}.disabled(true)
                PantrixRadioButton(selected: true, accessibilityLabel: "Disabled, on") {}.disabled(true)
            }
            PantrixRadioButton(selected: false, label: "Not selected") {}
            PantrixRadioButton(
                selected: true,
                label: "Selected",
                supportingText: "With a line of help under its label"
            ) {}
            PantrixRadioButton(selected: true, label: longLabel) {}
            PantrixRadioButton(
                selected: false,
                label: "Pay by card",
                supportingText: "Choose how to pay",
                error: true
            ) {}
            PantrixRadioButton(selected: false, label: "Disabled") {}.disabled(true)
            PantrixRadioButton(
                selected: true,
                label: "Disabled and selected",
                supportingText: "Its help is disabled with it"
            ) {}
            .disabled(true)
        }
    }
}

private struct RadioGroupScene: View {
    private let payments: [PantrixRadioOption<String>] = [
        .init(value: "card", label: "Card"), .init(value: "transfer", label: "Bank transfer")
    ]

    var body: some View {
        SceneFrame { _ in
            PantrixRadioGroup(
                options: [
                    .init(value: "standard", label: "Standard", supportingText: "Three to five working days"),
                    .init(value: "express", label: "Express", supportingText: "The next working day"),
                    .init(
                        value: "pickup",
                        label: "Pick up in store",
                        supportingText: "Not in your city yet",
                        enabled: false
                    )
                ],
                selected: .constant("standard"),
                label: "Delivery",
                supportingText: "You can change it until the order ships"
            )
            PantrixRadioGroup(
                options: ["XS", "S", "M", "L", "XL", "XXL"].map { .init(value: $0, label: $0) },
                selected: .constant("M"),
                orientation: .horizontal,
                label: "Size"
            )
            PantrixRadioGroup(
                options: payments,
                selected: .constant(String?.none),
                label: "Payment",
                supportingText: "Choose how to pay",
                error: true
            )
            PantrixRadioGroup(
                options: payments,
                selected: .constant("card"),
                orientation: .horizontal,
                label: "Disabled",
                supportingText: "Its label and its help are disabled with it"
            )
            .disabled(true)
        }
    }
}

private struct SwitchButtonScene: View {
    var body: some View {
        SceneFrame { theme in
            HStack(spacing: theme.spacing.sm) {
                PantrixSwitchButton(checked: .constant(false), accessibilityLabel: "Off")
                PantrixSwitchButton(checked: .constant(true), accessibilityLabel: "On")
                PantrixSwitchButton(checked: .constant(false), accessibilityLabel: "Dimmed").disabled(true)
                PantrixSwitchButton(checked: .constant(true), accessibilityLabel: "Dim, on").disabled(true)
            }
            PantrixSwitchButton(checked: .constant(false), label: "Off")
            PantrixSwitchButton(
                checked: .constant(true),
                label: "On",
                supportingText: "With a line of help under its label"
            )
            PantrixSwitchButton(checked: .constant(true), label: longLabel)
            PantrixSwitchButton(
                checked: .constant(false),
                label: "Two-step sign-in",
                supportingText: "Your organisation needs it on",
                error: true
            )
            PantrixSwitchButton(checked: .constant(false), label: "Disabled").disabled(true)
            PantrixSwitchButton(
                checked: .constant(true),
                label: "Disabled and on",
                supportingText: "Its help is disabled with it"
            )
            .disabled(true)
        }
    }
}
