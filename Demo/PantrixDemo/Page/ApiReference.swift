import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The API of a page: each of its declarations in a section that opens, with how it is written, what it says and what
/// it takes. It is read from the library's own source, which the app carries.
struct ApiReference: View {
    @State private var entries: [ApiEntry]?
    @State private var expanded: Set<String> = ["api-0"]
    let names: [String]

    var body: some View {
        Group {
            if let entries {
                PantrixAccordion(
                    sections: entries.enumerated().map { place, entry in
                        PantrixAccordionSection(
                            key: "api-\(place)",
                            title: entry.name,
                            subtitle: entry.label,
                            tagKey: "api_\(place)"
                        ) {
                            PantrixTestScope("api_\(place)") { ApiBody(entry: entry) }
                        }
                    },
                    expanded: $expanded,
                    variant: .separated,
                    tagKey: "api"
                )
            } else {
                PantrixSpinner(accessibilityLabel: String(localized: "Reading the API"))
                    .frame(maxWidth: .infinity)
            }
        }
        .task(id: DemoSpeech.shared.language) {
            let isTurkish = DemoSpeech.shared.language == .turkish
            entries = await LibrarySource.shared.entries(names, inTurkish: isTurkish)
        }
    }
}

extension ApiEntry {
    /// What the declaration is, and how much there is of it: `View · 14 parameters`.
    fileprivate var label: String {
        let what =
            switch kind {
            case .function: String(localized: "Function")
            case .enumeration: String(localized: "Enum")
            case .classType, .actorType: String(localized: "Class")
            case .protocolType: String(localized: "Protocol")
            case .structure where isView: String(localized: "View")
            case .structure: String(localized: "Struct")
            default: String(localized: "Property")
            }
        let parameters = Set(calls.flatMap { $0.parameters.map(\.name) }).count
        let count = isView || kind == .function ? parameters : members.count
        guard count > 0 else { return what }
        let counted =
            if isView || kind == .function {
                count == 1 ? String(localized: "1 parameter") : String(localized: "\(count) parameters")
            } else if kind == .enumeration {
                count == 1 ? String(localized: "1 value") : String(localized: "\(count) values")
            } else {
                count == 1 ? String(localized: "1 member") : String(localized: "\(count) members")
            }
        return "\(what) · \(counted)"
    }
}

private struct ApiBody: View {
    @Environment(\.pantrixTheme) private var theme
    let entry: ApiEntry

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.lg) {
            DocBlocks(blocks: entry.text.blocks)
            if !entry.signature.isEmpty {
                part(String(localized: "Signature")) { DemoCode(code: entry.signature, tagKey: "signature") }
            }
            ForEach(entry.calls) { call in
                CallBody(call: call, tagKey: call.id == 0 ? "signature" : "signature_\(call.id)")
            }
            if !entry.members.isEmpty {
                part(entry.kind == .enumeration ? String(localized: "Values") : String(localized: "Members")) {
                    ForEach(entry.members) { member in
                        if member.id > 0 { PantrixHorizontalDivider() }
                        ApiRow(name: member.name, type: member.type, blocks: member.text.blocks)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func part(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            ApiLabel(text: title)
            content()
        }
    }
}

/// One way to make or to call something: how it is written, and each thing it takes.
private struct CallBody: View {
    @Environment(\.pantrixTheme) private var theme
    let call: ApiEntry.Call
    let tagKey: String

    /// The parameters that something is said of.
    private var told: [SwiftParameter] { call.parameters.filter { call.text.parameters[$0.name] != nil } }

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            ApiLabel(text: String(localized: "Signature"))
            DocBlocks(blocks: call.text.blocks)
            DemoCode(code: call.signature, tagKey: tagKey)
        }
        if !told.isEmpty {
            VStack(alignment: .leading, spacing: theme.spacing.sm) {
                ApiLabel(text: String(localized: "Parameters"))
                ForEach(Array(told.enumerated()), id: \.element.name) { place, parameter in
                    if place > 0 { PantrixHorizontalDivider() }
                    ApiRow(
                        name: parameter.name,
                        type: parameter.type,
                        standard: parameter.standard,
                        blocks: [.text(call.text.parameters[parameter.name] ?? "")]
                    )
                }
            }
        }
        if !call.text.returns.isEmpty {
            VStack(alignment: .leading, spacing: theme.spacing.sm) {
                ApiLabel(text: String(localized: "Returns"))
                MarkedText(call.text.returns, style: theme.typography.footnote)
            }
        }
    }
}

private struct ApiRow: View {
    @Environment(\.pantrixTheme) private var theme
    let name: String
    let type: String
    var standard: String?
    let blocks: [DocBlock]

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.xs) {
            FlowRow(spacing: theme.spacing.sm) {
                PantrixText(name, style: theme.typography.code, color: theme.colors.primary.color)
                if !type.isEmpty {
                    PantrixText(type, style: theme.typography.code, color: theme.colors.textSecondary)
                }
                if let standard {
                    PantrixText("= \(standard)", style: theme.typography.code, color: theme.colors.textSecondary)
                }
            }
            .environment(\.layoutDirection, .leftToRight)
            DocBlocks(blocks: blocks, style: theme.typography.footnote)
        }
        .padding(.vertical, theme.spacing.xs)
    }
}

private struct ApiLabel: View {
    @Environment(\.pantrixTheme) private var theme
    let text: String

    var body: some View {
        PantrixText(text, style: theme.typography.label, color: theme.colors.textSecondary)
    }
}
