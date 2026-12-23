import PantrixFoundation
import SwiftUI

/// Words that lead somewhere: to another screen of the app, or to a page on the web.
///
/// It is underlined, so that it is not told from the text around it by its colour alone, and as tall as a finger needs.
/// A screen reader hears a link.
///
/// ```swift
/// PantrixLink(String(localized: "Privacy policy"), url: privacy, tagKey: "privacy")
/// ```
public struct PantrixLink: View {
    private var around = Surroundings()
    @Environment(\.openURL) private var openURL
    @Environment(\.pantrixTextStyle) private var base
    private let text: String
    private let style: PantrixTextStyle?
    private let color: Color?
    private var rowHeight: CGFloat?
    private let tagKey: String?
    private let url: URL?
    private let action: () -> Void

    /// Makes a link to somewhere in the app.
    ///
    /// - Parameters:
    ///   - text: The words.
    ///   - style: The words' style: the base text unless given.
    ///   - color: The words' colour: the theme's `primary` unless given.
    ///   - tagKey: The link's automation key: the link is `Link_<tagKey>`. Without one it has no tag.
    ///   - action: Goes there.
    public init(
        _ text: String,
        style: PantrixTextStyle? = nil,
        color: Color? = nil,
        tagKey: String? = nil,
        action: @escaping () -> Void
    ) {
        self.text = text
        self.style = style
        self.color = color
        self.tagKey = tagKey
        url = nil
        self.action = action
    }

    /// Makes a link to an address, which the system opens. An app that opens its own addresses gives SwiftUI's
    /// `openURL` action.
    ///
    /// - Parameters:
    ///   - text: The words.
    ///   - url: The address.
    ///   - style: The words' style: the base text unless given.
    ///   - color: The words' colour: the theme's `primary` unless given.
    ///   - tagKey: The link's automation key: the link is `Link_<tagKey>`. Without one it has no tag.
    public init(
        _ text: String,
        url: URL,
        style: PantrixTextStyle? = nil,
        color: Color? = nil,
        tagKey: String? = nil
    ) {
        self.text = text
        self.style = style
        self.color = color
        self.tagKey = tagKey
        self.url = url
        action = {}
    }

    /// This link in a list of them whose rows are lower than a finger's target.
    func inARow(of height: CGFloat) -> PantrixLink {
        var link = self
        link.rowHeight = height
        return link
    }

    public var body: some View {
        let theme = around.theme
        let ink = color ?? theme.colors.primary.color
        let tag = around.tag("Link", tagKey)
        Button {
            around.track("Link", "click", tag: tag, props: ["external": "\(url != nil)"])
            if let url { openURL(url) } else { action() }
        } label: {
            PantrixText(
                text,
                style: base.merged(with: style),
                color: around.isEnabled ? ink : theme.colors.textDisabled,
                textAlign: .leading
            )
            // Still underlined while it may not be followed: without the line it would read as plain text.
            .underline()
        }
        .buttonStyle(
            PressStyle { label, state in
                label
                    .background { Highlight(state: state, ink: ink, ring: around.ring) }
                    // The target's height alone is kept: a link starts where a text over it starts.
                    .frame(minHeight: rowHeight ?? theme.platform.minTouchTarget)
                    .contentShape(.rect)
            }
        )
        .accessibilityRemoveTraits(.isButton)
        .accessibilityAddTraits(.isLink)
        .checkName("Link", name: text)
        .pantrixTestTag(tag)
    }
}

/// What a pointer, a press and the keyboard's focus draw behind a link's words.
private struct Highlight: View {
    let state: PressState
    let ink: Color
    let ring: Color

    var body: some View {
        if state.isPressed {
            ink.opacity(0.2)
        } else if state.isHovered {
            ink.opacity(0.12)
        } else if state.isFocused {
            ring.opacity(0.12)
        }
    }
}
