import PantrixFoundation
import SwiftUI

/// The find bar over an editor's lines: the search field with its three switches, which match of how many is selected,
/// the buttons that go to the match before and after, and the one that closes the bar; under them the replace field and
/// its two buttons. Where the editor is narrow, what does not fit beside the search field goes on a row of its own.
struct CodeFindBar: View {
    @Bindable var find: PantrixCodeFind
    let state: PantrixCodeEditorState
    let screen: CodeEditorScreen
    let isEditable: Bool
    let tag: String?
    /// Closes the bar and gives the editor the focus back.
    let close: () -> Void
    @Environment(\.pantrixTheme) private var theme
    @FocusState private var isSearching: Bool

    /// The least room a field takes before what is beside it goes on a row of its own, and the count of the matches, so
    /// that the bar does not move as it grows.
    private static let leastField: CGFloat = 240
    private static let leastCount: CGFloat = 48

    var body: some View {
        let spacing = theme.spacing
        VStack(alignment: .leading, spacing: spacing.xs) {
            beside(spacing.xs) {
                query
            } then: {
                steps
            }
            if isEditable, find.replacing {
                beside(spacing.xs) {
                    replacement
                } then: {
                    replaceButtons
                }
            }
        }
        .padding(spacing.sm)
        .environment(\.pantrixTestScope, tag)
        .onKeyPress(.escape) {
            close()
            return .handled
        }
        .onChange(of: find.asked, initial: true) { isSearching = true }
        .onChange(of: said) { _, words in if !words.isEmpty { announce(words, isUrgent: false) } }
    }

    /// A field with what stands at its end, on one row where the field keeps the least room it needs, or on two.
    private func beside(_ spacing: CGFloat, @ViewBuilder _ field: () -> some View, @ViewBuilder then: () -> some View)
        -> some View
    {
        let (field, then) = (field(), then())
        return ViewThatFits(in: .horizontal) {
            HStack(spacing: spacing) {
                field.frame(minWidth: Self.leastField, idealWidth: Self.leastField, maxWidth: .infinity)
                then.fixedSize()
            }
            VStack(alignment: .leading, spacing: spacing) {
                field
                then
            }
        }
    }

    // MARK: Finding

    private var query: some View {
        HStack(spacing: theme.spacing.xs) {
            if isEditable {
                PantrixIconButton(
                    find.replacing ? .chevronDown : .chevronForward,
                    accessibilityLabel: theme.strings.replace,
                    size: .small,
                    tagKey: "replacing"
                ) { find.replacing.toggle() }
                .accessibilityValue(find.replacing ? theme.strings.expanded : theme.strings.collapsed)
            }
            PantrixTextField(
                text: $find.search.text,
                placeholder: theme.strings.search,
                supportingText: find.search.isValid ? nil : theme.strings.invalidRegularExpression,
                error: !find.search.isValid,
                accessibilityLabel: theme.strings.search,
                tagKey: "find",
                trailingIcon: { switches }
            )
            .focused($isSearching)
            .autocorrectionDisabled()
            .textInputAutocapitalization(.never)
            .submitLabel(.search)
            .onSubmit { state.findNext(find.search) }
            .onKeyPress(keys: [.return]) { press in
                guard press.modifiers.contains(.shift) else { return .ignored }
                state.findNext(find.search, backwards: true)
                return .handled
            }
        }
    }

    private var switches: some View {
        HStack(spacing: 0) {
            toggle("Aa", theme.strings.matchCase, "matchCase", $find.search.matchCase)
            toggle("ab", theme.strings.wholeWord, "wholeWord", $find.search.wholeWord)
            toggle(".*", theme.strings.regularExpression, "regex", $find.search.regex)
        }
    }

    /// A switch of the search, which shows a sign: filled while it is on, and read out as selected.
    private func toggle(_ sign: String, _ name: String, _ tagKey: String, _ isOn: Binding<Bool>) -> some View {
        PantrixIconButton(
            accessibilityLabel: name,
            variant: isOn.wrappedValue ? .soft : .text,
            size: .small,
            tagKey: tagKey,
            action: { isOn.wrappedValue.toggle() },
            content: { PantrixText(sign, style: theme.typography.code, color: theme.colors.primary.color).fixedSize() }
        )
        .accessibilityAddTraits(isOn.wrappedValue ? .isSelected : [])
    }

    private var steps: some View {
        HStack(spacing: 0) {
            PantrixText(said, style: theme.typography.label, color: theme.colors.textSecondary)
                .frame(minWidth: Self.leastCount, alignment: .leading)
            PantrixIconButton(
                .chevronUp,
                accessibilityLabel: theme.strings.previousMatch,
                size: .small,
                tagKey: "previous"
            ) { state.findNext(find.search, backwards: true) }
            PantrixIconButton(.chevronDown, accessibilityLabel: theme.strings.nextMatch, size: .small, tagKey: "next") {
                state.findNext(find.search)
            }
            PantrixIconButton(
                .close,
                accessibilityLabel: theme.strings.close,
                size: .small,
                tagKey: "close",
                action: close
            )
        }
    }

    /// Which match of how many is selected, how many there are while none is, that there are none, or nothing while
    /// there is no search or the matches of a long text are being looked for.
    private var said: String {
        guard let matches = screen.matches, matches.revision == state.revision else { return "" }
        let strings = theme.strings
        if matches.ranges.isEmpty { return strings.noMatches }
        return matches.position(of: state.selection).map { strings.matchPosition($0, count: matches.ranges.count) }
            ?? strings.matchCount(matches.ranges.count)
    }

    // MARK: Replacing

    private var replacement: some View {
        PantrixTextField(
            text: $find.replacement,
            placeholder: theme.strings.replace,
            accessibilityLabel: theme.strings.replace,
            tagKey: "replacement"
        )
        .autocorrectionDisabled()
        .textInputAutocapitalization(.never)
        .submitLabel(.done)
        .onSubmit { state.replaceNext(find.search, with: find.replacement) }
    }

    private var replaceButtons: some View {
        HStack(spacing: theme.spacing.xs) {
            PantrixButton(theme.strings.replace, variant: .outline, size: .small, tagKey: "replace") {
                state.replaceNext(find.search, with: find.replacement)
            }
            PantrixButton(theme.strings.replaceAll, variant: .outline, size: .small, tagKey: "replaceAll") {
                state.replaceAll(find.search, with: find.replacement)
            }
        }
    }
}
