import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A text with the marks of documentation: `code`, **strong** and *slanted*.
struct MarkedText: View {
    @Environment(\.pantrixTheme) private var theme
    private let text: String
    private let style: PantrixTextStyle?
    private let color: Color?
    private let tagKey: String?

    init(_ text: String, style: PantrixTextStyle? = nil, color: Color? = nil, tagKey: String? = nil) {
        self.text = text
        self.style = style
        self.color = color
        self.tagKey = tagKey
    }

    var body: some View {
        PantrixText(marked, style: style ?? theme.typography.body, color: color, tagKey: tagKey)
    }

    private var marked: AttributedString {
        let options = AttributedString.MarkdownParsingOptions(interpretedSyntax: .inlineOnlyPreservingWhitespace)
        guard var marked = try? AttributedString(markdown: text, options: options) else {
            return AttributedString(text)
        }
        let isSmall = (style ?? theme.typography.body).size ?? 16 < 15
        for run in marked.runs where run.inlinePresentationIntent?.contains(.code) == true {
            marked[run.range].inlinePresentationIntent = nil
            marked[run.range].font = .system(isSmall ? .footnote : .callout, design: .monospaced)
            marked[run.range].backgroundColor = theme.colors.neutral.container.opacity(0.6)
        }
        return marked
    }
}

/// The parts of a documentation, one under another: paragraphs, the items of a list, and code.
struct DocBlocks: View {
    @Environment(\.pantrixTheme) private var theme
    let blocks: [DocBlock]
    var style: PantrixTextStyle?
    var color: Color?

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            ForEach(Array(blocks.enumerated()), id: \.offset) { place, block in
                switch block {
                case .text(let text): MarkedText(text, style: style, color: color).maxContentWidth()
                case .bullet(let text): DocBullet(text: text, style: style, color: color).maxContentWidth()
                case .code(let code): DemoCode(code: code, tagKey: "code_\(place + 1)")
                }
            }
        }
    }
}

/// An item of a list, after its dot.
struct DocBullet: View {
    @Environment(\.pantrixTheme) private var theme
    let text: String
    var style: PantrixTextStyle?
    var color: Color?

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: theme.spacing.sm) {
            Circle()
                .fill(color ?? theme.colors.textSecondary)
                .frame(width: 5, height: 5)
                .alignmentGuide(.firstTextBaseline) { $0[.bottom] + 3 }
            MarkedText(text, style: style, color: color)
        }
    }
}

/// The heading of a part of a page, and a line under it.
struct SectionTitle: View {
    @Environment(\.pantrixTheme) private var theme
    let title: String
    var summary: String?

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.xs) {
            PantrixText(title, style: theme.typography.title, role: .heading(level: 2))
            if let summary {
                MarkedText(summary, style: theme.typography.footnote, color: theme.colors.textSecondary)
            }
        }
    }
}

/// A piece of Swift, coloured and ready to be copied. A snackbar says that it was.
struct DemoCode: View {
    @Environment(\.pantrixSnackbars) private var snackbars
    let code: String
    var isFramed = true
    let tagKey: String

    var body: some View {
        PantrixCodeBlock(
            code,
            tokens: SwiftTokens.tokens(of: code),
            style: isFramed ? nil : PantrixCodeBlockStyle(shape: .fixed(.rectangle), borderWidth: 0),
            tagKey: tagKey
        ) { copied in
            let message =
                copied
                ? String(localized: "Code copied to the clipboard") : String(localized: "The code could not be copied")
            Task { await snackbars?.show(message) }
        }
    }
}
