import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The small components, each to be tried.
struct ElementsPage: View {
    var body: some View {
        Page("Elements") {
            Part("Buttons") { Buttons() }
            Part("Choices") { Selections() }
            Part("Form") { SignUp() }
            Part("Chips and badges") { Chips() }
            Part("Pictures") { Pictures() }
            Part("Loading") { Loading() }
            Part("Files") { Files() }
        }
    }
}

private struct Buttons: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isLoading = false
    @State private var presses = 0

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: theme.spacing.sm) {
                ForEach(PantrixButtonVariant.allCases, id: \.self) { variant in
                    PantrixButton("\(variant)", variant: variant, tagKey: "\(variant)") { presses += 1 }
                }
            }
        }
        .scrollIndicators(.hidden)
        PantrixText(String(localized: "Pressed \(presses) times"), color: theme.colors.textSecondary, tagKey: "presses")
        PantrixButton(String(localized: "Continue"), loading: isLoading, fullWidth: true, tagKey: "continue") {
            isLoading = true
            Task {
                try? await Task.sleep(for: .seconds(2))
                isLoading = false
            }
        } trailingIcon: {
            PantrixIcon(.arrowForward)
        }
        HStack(spacing: theme.spacing.xs) {
            ForEach(PantrixButtonSize.allCases, id: \.self) { size in
                PantrixIconButton(
                    .star,
                    accessibilityLabel: String(localized: "Star"),
                    variant: .soft,
                    size: size,
                    tagKey: "\(size)"
                ) {
                    presses += 1
                }
            }
        }
        PantrixButtonGroup(
            buttons: [
                .init(String(localized: "Copy"), icon: .copy, tagKey: "copy") { presses += 1 },
                .init(String(localized: "Paste"), enabled: false, tagKey: "paste") {},
                .init(icon: .moreHorizontal, accessibilityLabel: String(localized: "More"), tagKey: "more") {
                    presses += 1
                }
            ],
            tagKey: "clipboard"
        )
        PantrixLink(String(localized: "Forgot your password?"), tagKey: "password") { presses += 1 }
        PantrixKeycaps(shortcut: PantrixShortcut("k", command: true, shift: true))
    }
}

private struct Selections: View {
    @State private var remembers = true
    @State private var isOn = false
    @State private var plan = "pro"
    @State private var span = "week"

    var body: some View {
        PantrixCheckbox(checked: $remembers, label: String(localized: "Remember me"), tagKey: "remember")
        PantrixSwitchButton(
            checked: $isOn,
            label: String(localized: "Notifications"),
            supportingText: String(localized: "Once a day at the most"),
            controlPosition: .end,
            tagKey: "notifications"
        )
        PantrixRadioGroup(
            options: [
                .init(value: "free", label: String(localized: "Free"), tagKey: "free"),
                .init(value: "pro", label: String(localized: "Professional"), tagKey: "pro"),
                .init(value: "team", label: String(localized: "Team"), enabled: false, tagKey: "team")
            ],
            selected: $plan,
            label: String(localized: "Plan"),
            tagKey: "plan"
        )
        PantrixSegmentButton(
            options: [
                .init(value: "day", label: String(localized: "Day"), tagKey: "day"),
                .init(value: "week", label: String(localized: "Week"), tagKey: "week"),
                .init(value: "month", label: String(localized: "Month"), tagKey: "month")
            ],
            selected: $span,
            accessibilityLabel: String(localized: "Span"),
            tagKey: "span"
        )
    }
}

private struct SignUp: View {
    @State private var form = PantrixFormState()
    @State private var isSent = false

    var body: some View {
        PantrixCheckbox(
            field: form.field("terms", false, .mustBeTrue(String(localized: "Accept the terms to go on"))),
            label: String(localized: "I accept the terms")
        )
        PantrixRadioGroup(
            field: form.field("pay", String?.none, .required(String(localized: "Choose how to pay"))),
            options: [
                .init(value: "card", label: String(localized: "Card"), tagKey: "card"),
                .init(value: "transfer", label: String(localized: "Bank transfer"), tagKey: "transfer")
            ],
            orientation: .horizontal
        )
        PantrixButton(String(localized: "Send"), form: form, tagKey: "send") {
            Task { await form.submit { isSent = true } }
        }
        if isSent { PantrixText(String(localized: "It is sent"), tagKey: "sent") }
    }
}

private struct Chips: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isVegan = false
    @State private var languages = ["Swift", "Kotlin"]

    var body: some View {
        HStack(spacing: theme.spacing.sm) {
            PantrixChip(String(localized: "Vegan"), selected: $isVegan, tagKey: "vegan")
            ForEach(languages, id: \.self) { language in
                PantrixChip(language, tagKey: language, onRemove: { languages.removeAll { $0 == language } })
            }
        }
        HStack(spacing: theme.spacing.xl) {
            PantrixBadgedBox {
                PantrixIcon(.inbox)
            } badge: {
                PantrixBadge(count: 3, accessibilityLabel: String(localized: "Unread"))
            }
            PantrixBadgedBox(overlap: .circular) {
                PantrixAvatar(accessibilityLabel: "Ada Lovelace", initials: "AL", tone: .primary)
            } badge: {
                PantrixBadge(tone: .success, accessibilityLabel: String(localized: "Online"), pulse: true)
            }
            PantrixBadge(count: 1200, accessibilityLabel: String(localized: "Unread"))
        }
    }
}

private struct Pictures: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing.md) {
            ForEach(Array(zip(PantrixAvatarTone.allCases, ["AL", "GH", "KJ", "MR", "ŞÖ", "WY"])), id: \.0) {
                PantrixAvatar(accessibilityLabel: $0.1, initials: $0.1, tone: $0.0)
            }
        }
        PantrixImage(Image(systemName: "photo"), accessibilityLabel: nil, tint: theme.colors.textSecondary)
            .frame(height: 48)
        PantrixAutoText("1.250.000.000.000,00 TL", style: theme.typography.display)
        PantrixDivider(label: String(localized: "or"))
    }
}

private struct Loading: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var share = 25.0

    var body: some View {
        HStack(spacing: theme.spacing.lg) {
            PantrixSpinner()
            PantrixProgressCircle(value: share, accessibilityLabel: String(localized: "Storage"), tagKey: "storage") {
                PantrixText(theme.strings.percent(share / 100), style: theme.typography.caption)
            }
            PantrixButton(String(localized: "More"), variant: .outline, size: .small, tagKey: "progress") {
                share = share >= 100 ? 0 : share + 25
            }
        }
        PantrixSkeletonText(lines: 3)
    }
}

private struct Files: View {
    @State private var files: [PantrixFile] = []
    @State private var problem: String?

    var body: some View {
        PantrixFileDrop(
            accept: [.pdf, .images],
            multiple: true,
            maxSize: 10_000_000,
            supportingText: problem ?? String(localized: "PDF or a picture, up to 10 MB"),
            error: problem != nil,
            tagKey: "files"
        ) {
            files += $0
            problem = nil
        } onRejected: { rejected in
            problem = String(localized: "Not taken: \(rejected.map(\.file.name).formatted())")
        }
        ForEach(files, id: \.name) { file in
            PantrixFileItem(name: file.name, size: file.size, tagKey: file.name) {
                files.removeAll { $0.name == file.name }
            }
        }
    }
}
