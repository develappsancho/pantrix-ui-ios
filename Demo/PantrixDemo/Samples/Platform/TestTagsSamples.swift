import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The tag automation finds a component by: `Section.Component_key`. The tag comes from a key that is the same in every
/// language, not from the visible text: the tests do not break when the app opens in another language. On iOS it is the
/// component's accessibility identifier.
///
/// - **Key.** A component's `tagKey`, and in a component bound to a form the field's `id`:
///   `PantrixButton(_:tagKey:action:)` given `"pay"` becomes `Button_pay`. A component given no key has no tag.
/// - **Section.** `PantrixTestScope("Checkout") { … }` puts the section's name in front of the tags in it; nested
///   sections join: `Checkout.Payment.Button_pay`. `@Environment(\.pantrixTestScope)` is the section at that point.
/// - **Policy.** `PantrixTestTagPolicy.stable` tags, `.off` tags nothing; `PantrixTheme(testTagPolicy:)` gives it and
///   `theme.testTagPolicy` reads it.
/// - **Your own component.** `pantrixTestTagOf(_:tagKey:scope:)` makes a tag by the same rule, and `pantrixTestTag(_:)`
///   puts it on a view. The key of a control built on a component is `derivedTagKey(_:part:)`.
/// - **What a test looks for.** The same `pantrixTestTagOf(_:tagKey:scope:)` gives the tag a component carries with a
///   key and in a section, without building the screen: a UI test or a flow of Maestro looks for this tag.
enum TestTagsSamples: DemoSamples {
    static let api = [
        "PantrixTestScope", "EnvironmentValues.pantrixTestScope", "PantrixTestTagPolicy",
        "PantrixThemeValues.testTagPolicy", "View.pantrixTestTag", "derivedTagKey", "pantrixTestTagOf"
    ]

    static let examples = [
        DemoExample("A button in a section") { TestTagsInAScopeSample() },
        DemoExample("Your own component's tag") { TestTagsOwnComponentSample() },
        DemoExample("A release with no tags") { TestTagsOffSample() },
        DemoExample("The tag a test looks for") { TestTagsLookedForSample() }
    ]
}

/// A button's tag inside two sections. The button was given only `tagKey: "pay"`; the sections (`PantrixTestScope`) put
/// their names in front of the tag. The line underneath builds the same tag with `pantrixTestTagOf`, out of the section
/// it reads from the environment (`\.pantrixTestScope`), and reads the policy from `theme.testTagPolicy`.
private struct TestTagsInAScopeSample: View {
    var body: some View {
        PantrixTestScope("Checkout") {
            PantrixTestScope("Payment") { PaymentPart() }
        }
    }
}

/// The part of a screen the button is in: it reads the section it stands in.
private struct PaymentPart: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixTestScope) private var scope

    var body: some View {
        let tag = pantrixTestTagOf("Button", tagKey: "pay", scope: scope)
        let policy = "\(theme.testTagPolicy)"
        PantrixButton(String(localized: "Pay"), tagKey: "pay") {}
        PantrixText(
            String(localized: "Tag: \(tag) · section: \(scope ?? "-") · policy: \(policy)"),
            style: theme.typography.footnote,
            color: theme.colors.textSecondary
        )
    }
}

/// The app's own component is tagged by the same rule: `PriceRow` builds its tag with `pantrixTestTagOf` and puts it on
/// itself with `pantrixTestTag`. The button in it is built on the row: its key is `derivedTagKey("total", part:
/// "edit")`, `total_edit`. The line underneath writes the tags.
///
/// The row is a container of what stands in it (`accessibilityElement(children: .contain)`): without that, iOS gives
/// the row's identifier to everything in the row.
private struct TestTagsOwnComponentSample: View {
    var body: some View {
        PriceRow(label: String(localized: "Total"), amount: String(localized: "TRY 1,240"), tagKey: "total")
    }
}

/// A row with an amount: a tag of its own, and a button that is built on it.
private struct PriceRow: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixTestScope) private var scope
    let label: String
    let amount: String
    let tagKey: String

    var body: some View {
        let tag = pantrixTestTagOf("PriceRow", tagKey: tagKey, scope: scope)
        let editKey = derivedTagKey(tagKey, part: "edit")
        HStack(spacing: theme.spacing.md) {
            PantrixText("\(label): \(amount)")
            PantrixButton(String(localized: "Edit"), tagKey: editKey) {}
        }
        .accessibilityElement(children: .contain)
        .pantrixTestTag(tag)
        PantrixText(
            String(localized: "Row: \(tag) · the button's key: \(editKey)"),
            style: theme.typography.footnote,
            color: theme.colors.textSecondary
        )
    }
}

/// A release with no tags: a theme given `testTagPolicy: .off` puts no tag in the tree. A component still knows its
/// tag, and its events go with it: `pantrixTestTagOf` builds the tag, and `pantrixTestTag` leaves it out of the tree.
/// An `accessibilityIdentifier` the app sets itself still stays: for the few tags an outside tool expects.
private struct TestTagsOffSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixTheme(testTagPolicy: .off) {
            let tag = pantrixTestTagOf("Button", tagKey: "save")
            PantrixText(
                String(localized: "The events' tag: \(tag) · in the tree: none"),
                style: theme.typography.footnote
            )
        }
    }
}

/// The tag a test looks for, without building the screen: `pantrixTestTagOf("Button", tagKey: "Save draft", scope:
/// "Editor")`. The key goes into the tag in small letters, with `_` in the place of what is not a letter from a to z or
/// a digit, and is cut after 32 of them: `Editor.Button_save_draft`. It is the tag the button carries on the screen
/// too.
private struct TestTagsLookedForSample: View {
    var body: some View {
        PantrixTestScope("Editor") { DraftPart() }
    }
}

/// The part of an editor the button is in.
private struct DraftPart: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixTestScope) private var scope

    var body: some View {
        let carried = pantrixTestTagOf("Button", tagKey: "Save draft", scope: scope)
        let lookedFor = pantrixTestTagOf("Button", tagKey: "Save draft", scope: "Editor")
        PantrixButton(String(localized: "Save draft"), tagKey: "Save draft") {}
        PantrixText(
            String(localized: "Looked for: \(lookedFor) · carried: \(carried)"),
            style: theme.typography.footnote,
            color: theme.colors.textSecondary
        )
    }
}
