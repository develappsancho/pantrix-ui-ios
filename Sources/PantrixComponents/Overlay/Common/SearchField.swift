import PantrixFoundation
import SwiftUI

/// What the field of a list is written in, on the list's own fill.
struct SearchInk: Hashable {
    let text: Color
    let placeholder: Color
    let icon: Color
}

/// The field a list is searched by: a text field with no box of its own.
struct SearchField: View {
    /// The field's name without `Pantrix`, which its tag starts with.
    let component: String
    @Binding var query: String
    /// What it shows while it is empty, and what a screen reader calls it.
    let placeholder: String
    var style: PantrixTextFieldStyle?
    var colors: PantrixTextFieldColors?
    let ink: SearchInk
    let tagKey: String?

    var body: some View {
        FieldCore(
            component,
            text: $query,
            parts: FieldParts(placeholder: placeholder, accessibilityLabel: placeholder, showsClearButton: true),
            input: FieldInput(),
            skin: .outlined(style, own),
            leading: SearchIcon(style: style),
            trailing: EmptyView(),
            tagKey: tagKey
        )
        // What is typed is looked for as it is typed: a keyboard that puts a word of its own in its place would search
        // for something else.
        .autocorrectionDisabled()
        .textInputAutocapitalization(.never)
        .submitLabel(.done)
    }

    private var own: PantrixTextFieldColors {
        var own = colors ?? PantrixTextFieldColors()
        (own.container, own.border, own.hoveredBorder, own.focusedBorder) = (.clear, .clear, .clear, .clear)
        (own.text, own.placeholder, own.icon) = (ink.text, ink.placeholder, ink.icon)
        return own
    }
}

private struct SearchIcon: View {
    let style: PantrixTextFieldStyle?
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let own = theme.style(PantrixTextFieldStyle.self, override: style)
        PantrixIcon(.search, size: theme.iconSize(own.iconSize ?? .large))
    }
}
