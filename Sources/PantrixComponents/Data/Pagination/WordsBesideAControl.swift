import PantrixFoundation
import SwiftUI

/// Words and, beside them, the control they name: the row a `PantrixPageSize` and a `PantrixPageJump` are.
///
/// The control has the width it asks for and the words what it leaves, on one line that is cut where that is too
/// little. The words are for the eye alone: a screen reader is told them as the control's name.
struct WordsBesideAControl<Control: View>: View {
    let words: String
    let tag: String?
    @ViewBuilder let control: Control
    private var around = Surroundings()

    init(words: String, tag: String?, @ViewBuilder control: () -> Control) {
        self.words = words
        self.tag = tag
        self.control = control()
    }

    var body: some View {
        let theme = around.theme
        // The theme's disabled text is a colour for its own grounds: on a fill the words are a share of what is written
        // there.
        let ink = around.isEnabled ? nil : around.written?.disabledOnAFill ?? theme.colors.textDisabled
        HStack(spacing: theme.spacing.sm) {
            PantrixText(words, style: theme.typography.label, color: ink, maxLines: 1, role: .decorative)
                .pantrixTestTag(tag.map { "\($0).Text_label" })
            control.layoutPriority(1)
        }
        .accessibilityElement(children: .contain)
        .pantrixTestTag(tag)
    }
}
