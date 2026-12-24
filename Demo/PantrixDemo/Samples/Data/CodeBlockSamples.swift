import Foundation
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// Code set out to be read: in the theme's code type, a line to a line, each part of it in the colour of what it is,
/// and ready to be copied. A usage example in a document, a file under review, a command and the difference between two
/// versions are shown this way.
///
/// The block does not know the language it shows. What colours the code are the tokens its caller gives (`tokens`):
/// which letters of the text are a keyword, which a string, which a comment. On this page a short reader of Swift and
/// Kotlin gives them, which stands in the code of the examples that use it; code given no tokens is written in one
/// colour.
///
/// - **Two forms.** `PantrixCodeBlock(_:)` shows a text. `PantrixCodeBlock(lines:)` takes the lines one by one: each
///   line carries its own tokens and what is said about it. `PantrixCodeLine.lines(of:tokens:)` gives the lines of a
///   text; a screen starts from there and marks the lines it wants.
/// - **Tokens.** There are ten kinds of token: plain text, comment, keyword, type, string, number, punctuation, the
///   names written before something (`@State`), the name of a member or a setting, and the name of an element of a
///   markup. Their colours come from the theme's roles; a comment is slanted as well. Where two tokens lie over the
///   same letters, the one given later colours them.
/// - **Header.** Over the code a header stands while there is something to say: `title`, mostly a file's name;
///   `language`, the language's name; `icon`; what the screen puts at its start with `leading` and at its end with
///   `trailing`. The copy button is at the header's end; when there is nothing else to say there is no header, and the
///   button stands over the code, in a strip of its own.
/// - **Copying.** The button copies all of the code, whatever part of it is on the screen. After a copy it shows a tick
///   for two seconds and tells VoiceOver too; `onCopy` reports whether the code got to the clipboard. A finger held on
///   a line copies that line as well, whole, by the system's own menu. `copyable: false` takes the button away, and
///   `selectable: false` the menu.
/// - **Line numbers.** `lineNumbers` writes each line's number before it; `firstLineNumber` gives the first line's
///   number: a part taken out of a file starts where it started there. The numbers are not copied and not read by
///   VoiceOver.
/// - **Scrolling sideways.** A line that does not fit the block is not broken: the code scrolls sideways and the line
///   numbers stay where they are. A line of code that has lost its indent cannot be read.
/// - **Lines that go on under themselves.** With `softWrap` a long line goes on under itself: for a narrow screen where
///   the words matter more than the columns.
/// - **Height.** In a block given a height with `.frame(height:)` the code scrolls in that height, under a header that
///   stays. A block given no height is, in a page that scrolls, as tall as its lines where it has no more than 300;
///   with longer code it is no taller than the window, scrolls in it, and builds only the lines on the screen.
/// - **Scroll bars.** Where it scrolls the block has iOS's own thin bar: at its side, and along its foot for code that
///   scrolls sideways. It shows only while the code moves. On an iPad a trackpad scrolls the code as a finger does.
/// - **Marks on lines.** A line's mark (`PantrixCodeMark`) draws the soft fill of its tone's role behind the line and a
///   bar in the role's colour down its left edge; with a `message`, the message stands under the line. There are six
///   tones: `.primary`, `.info`, `.success`, `.warning`, `.danger` and `.neutral`. All of a marked line is written in
///   the one colour the theme pairs with that fill.
/// - **The code's type.** `textStyle` sets the code in another style than the theme's `code`: smaller in a narrow
///   column.
/// - **Reading direction.** Code is written from left to right in every language; the words of the header and a mark's
///   message follow the app's direction.
/// - **Colour.** On the theme's own grounds each kind of token has a colour of its own. On one of the theme's role
///   colours all of the code is written in the one colour that reads there. A colour given with
///   `PantrixCodeBlockColors` is used, and one that is not stays the theme's.
/// - **Size.** Lines of code stand close: nothing in them is pressed. A line of the theme's code type is 20 points
///   tall, with one point over and one under it, and grows with Dynamic Type. The corners are the card's.
/// - **VoiceOver.** The code is read a line at a time; the line numbers are passed over. A mark's message is read after
///   its line, as one thing.
/// - **Automation.** With `tagKey` the block is `CodeBlock_<tagKey>`, a line of it `CodeBlock_<tagKey>.Line_<number>`,
///   the message under a line `CodeBlock_<tagKey>.Note_<number>`, and the button that copies
///   `CodeBlock_<tagKey>.Button_copy`. A copy is reported as `copy`, with whether it got to the clipboard. Nothing of
///   the code is reported.
enum CodeBlockSamples: DemoSamples {
    static let api = [
        "PantrixCodeBlock", "PantrixCodeLine.lines", "PantrixCodeLine", "PantrixCodeToken", "PantrixCodeTokenKind",
        "PantrixCodeMark", "PantrixCodeTone", "PantrixCodeBlockStyle", "PantrixCodeBlockColors"
    ]

    static let examples = [
        DemoExample("A snippet of code") { CodeBlockSnippetSample() },
        DemoExample("A file, in a height of its own") { CodeBlockFileSample() },
        DemoExample("A finding, under the line it is about") { CodeBlockFindingSample() },
        DemoExample("Lines added and taken out") { CodeBlockChangesSample() },
        DemoExample("The steps of a guide") { CodeBlockStepsSample() },
        DemoExample("Lines that go on under themselves") { CodeBlockWrappedSample() },
        DemoExample("Copying, and the end of the header") { CodeBlockCopySample() },
        DemoExample("Tabs in the header") { CodeBlockTabsSample() },
        DemoExample("In a card, in colours of its own") { CodeBlockInACardSample() },
        DemoExample("Tokens written by hand") { CodeBlockHandTokensSample() }
    ]
}

/// Reads short pieces of Swift and Kotlin for what is to be coloured in them. An app with a real reader of a language
/// gives what that finds.
private enum CodeReader {
    /// Each kind of token with the expression that finds it. Of two that start at one place the first is taken.
    private static let kinds: [(kind: PantrixCodeTokenKind, pattern: String)] = [
        (.comment, #"//.*|/\*[\s\S]*?\*/"#),
        (.stringLiteral, #""(?:\\.|[^"\\\n])*""#),
        (.annotation, #"@\w+"#),
        (.number, #"\b\d[\w.]*"#),
        (.keyword, #"\b(?:class|false|fun|if|import|let|package|private|return|some|struct|suspend|true|val|var)\b"#),
        (.type, #"\b[A-Z]\w*"#)
    ]

    /// The tokens of a code, placed by the letters of the whole text.
    static func tokens(of code: String) -> [PantrixCodeToken] {
        let pattern = kinds.map { "(\($0.pattern))" }.joined(separator: "|")
        let found =
            (try? NSRegularExpression(pattern: pattern))?
            .matches(in: code, range: NSRange(location: 0, length: code.utf16.count)) ?? []
        return found.compactMap { match in
            let place = kinds.indices.first { match.range(at: $0 + 1).length > 0 }
            return place.map {
                PantrixCodeToken(start: match.range.lowerBound, end: match.range.upperBound, kind: kinds[$0].kind)
            }
        }
    }
}

/// The code of a small view, which two of the examples show.
private enum GreetingCode {
    static let text = #"""
        struct Greeting: View {
            let name: String
            // The greeting a new account is met with.
            @State private var unread = 3

            var body: some View {
                PantrixText("Hello, \(name): \(unread) new messages")
            }
        }
        """#
}

/// What an app's `Package.swift` says of the library, which two of the examples show.
private enum PackageCode {
    static let text = """
        dependencies: [
            .product(name: "PantrixFoundation", package: "pantrix-ui-ios"),
            .product(name: "PantrixComponents", package: "pantrix-ui-ios")
        ]
        """
}

/// At its plainest: a text of code, the tokens that colour it, and the language's name. The block knows no language;
/// `tokens` says what is a keyword, what a string and what a comment. Here the page's own short reader, `CodeReader` at
/// the end of the code, gives them.
///
/// Keywords are in the colour of the theme's `primary` role, types in `info`, strings in `success`, numbers in
/// `warning`, and names that start with `@` in `textSecondary`; a comment is in that colour too, and slanted. The
/// button in the header copies all of the code and shows a tick for two seconds.
private struct CodeBlockSnippetSample: View {
    var body: some View {
        PantrixCodeBlock(
            GreetingCode.text,
            tokens: CodeReader.tokens(of: GreetingCode.text),
            language: "Swift",
            tagKey: "snippet"
        )
    }
}

/// A file: `title` gives its name, `icon` the icon before it, `lineNumbers` the line numbers. The block was given a
/// height with `.frame(height:)`: the code scrolls in it, under a header that stays.
///
/// A line that does not fit is not broken. Scroll the code sideways: the line numbers stay where they are, and the
/// lines pass under them. The bar at the foot, which shows while the code moves, says how far it has gone.
private struct CodeBlockFileSample: View {
    private static let repository = """
        package com.example.orders

        import kotlinx.coroutines.flow.Flow
        import kotlinx.coroutines.flow.map

        /** Reads the orders of an account, newest first. */
        class OrderRepository(private val api: OrderApi, private val cache: OrderCache, private val clock: Clock) {
            fun orders(account: String): Flow<List<Order>> = cache.observe(account).map { it.sortedBy(Order::placedAt) }

            suspend fun refresh(account: String) {
                val fresh = api.orders(account, since = cache.newest(account))
                cache.put(account, fresh, at = clock.now())
            }

            suspend fun cancel(order: Order): Boolean {
                if (order.shipped) return false
                api.cancel(order.id)
                cache.remove(order.id)
                return true
            }
        }
        """

    var body: some View {
        PantrixCodeBlock(
            Self.repository,
            tokens: CodeReader.tokens(of: Self.repository),
            title: "OrderRepository.kt",
            language: "Kotlin",
            icon: .folder,
            lineNumbers: true,
            tagKey: "file"
        )
        .frame(height: 220)
    }
}

/// A review: the finding stands under the line it is about. In the form that takes `lines` each line carries its own
/// mark; `PantrixCodeLine.lines(of:tokens:)` gives the lines of the text, and the screen marks the ones it wants. A
/// mark draws the soft fill of its tone's role behind the line and a bar in the role's colour down its left edge;
/// `message` is written under the line, after the tone's icon, and `source` stands at its end.
///
/// A marked line is written in the one colour the theme pairs with that fill. `firstLineNumber` gives where the part
/// started in its file: the finding's line carries its number in the file.
private struct CodeBlockFindingSample: View {
    private static let reviewed = """
        suspend fun token(): String {
            val cached = cache.token!!
            if (cached.isFresh()) return cached.value
            val fresh = api.refresh(cached.refreshToken)
            cache.keep(fresh, seconds = 3600)
            return fresh.value
        }
        """

    private var lines: [PantrixCodeLine] {
        var lines = PantrixCodeLine.lines(of: Self.reviewed, tokens: CodeReader.tokens(of: Self.reviewed))
        lines[1].mark = PantrixCodeMark(
            .danger,
            message: String(localized: "The token may be null here; `!!` brings the app down."),
            source: "kotlin:S2259"
        )
        lines[4].mark = PantrixCodeMark(
            .warning,
            message: String(localized: "The length of time belongs in a named constant.")
        )
        return lines
    }

    var body: some View {
        PantrixCodeBlock(
            lines: lines,
            title: "AuthRepository.kt",
            lineNumbers: true,
            firstLineNumber: 41,
            tagKey: "finding"
        )
    }
}

/// A mark with no message is a band alone: in the difference of two versions the lines added are in the `.success`
/// tone, the lines taken out in `.danger`. What the band means is said here by the `+` and the `-` at the line's start
/// too: a colour says nothing to one who cannot see it. VoiceOver is told the `description` with the line, "Added",
/// "Removed"; it is not written on the screen.
private struct CodeBlockChangesSample: View {
    private static let changes = #"""
          struct Greeting: View {
              let name: String

              var body: some View {
        -         PantrixText("Hello")
        +         PantrixText("Hello, \(name)")
        +         PantrixDivider()
              }
          }
        """#

    private var lines: [PantrixCodeLine] {
        PantrixCodeLine.lines(of: Self.changes, tokens: CodeReader.tokens(of: Self.changes)).map { line in
            var line = line
            if line.text.hasPrefix("+") {
                line.mark = PantrixCodeMark(.success, description: String(localized: "Added"))
            } else if line.text.hasPrefix("-") {
                line.mark = PantrixCodeMark(.danger, description: String(localized: "Removed"))
            }
            return line
        }
    }

    var body: some View {
        PantrixCodeBlock(lines: lines, title: "Greeting.swift", tagKey: "changes")
    }
}

/// Marks are the screen's data: when the step of a guide changes, other lines stand out. Here each step marks its own
/// lines in the `.primary` tone; change the step, and the band moves to the other lines.
private struct CodeBlockStepsSample: View {
    /// The lines each step has stand out, counted from nought.
    private static let marked = [0...1, 3...3, 5...7]

    @State private var step = 0

    private var lines: [PantrixCodeLine] {
        var lines = PantrixCodeLine.lines(of: GreetingCode.text, tokens: CodeReader.tokens(of: GreetingCode.text))
        for place in Self.marked[step] { lines[place].mark = PantrixCodeMark(.primary) }
        return lines
    }

    var body: some View {
        PantrixSegmentButton(
            options: [
                PantrixSegmentOption(value: 0, label: String(localized: "1. Signature"), tagKey: "signature"),
                PantrixSegmentOption(value: 1, label: String(localized: "2. State"), tagKey: "state"),
                PantrixSegmentOption(value: 2, label: String(localized: "3. Drawing"), tagKey: "drawing")
            ],
            selected: $step,
            fullWidth: false,
            tagKey: "step"
        )
        PantrixCodeBlock(lines: lines, lineNumbers: true, copyable: false, tagKey: "steps")
    }
}

/// A long command. With `softWrap` the line goes on under itself where it does not fit the block, and the block does
/// not scroll sideways; without it the command is one line, and the code scrolls sideways. Turn the switch and compare
/// the two.
///
/// A line that goes on under itself loses its indent: `softWrap` suits a command or a line of a log, not code whose
/// indent carries meaning.
private struct CodeBlockWrappedSample: View {
    private static let command = """
        xcodebuild test -scheme Orders -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
        -only-testing:OrdersTests/OrderRepositoryTests -quiet
        """

    @State private var wraps = true

    var body: some View {
        PantrixSwitchButton(
            checked: $wraps,
            label: String(localized: "Let a long line go on under itself"),
            tagKey: "code_wraps"
        )
        PantrixCodeBlock(Self.command, language: "Shell", softWrap: wraps, tagKey: "command")
    }
}

/// `onCopy` is called after the button was pressed, with whether the code got to the clipboard: a screen that says so
/// in its own way listens here. `trailing` puts something of the screen's own at the end of the header, before the
/// button that copies: here, the number of lines.
///
/// In the second block `copyable` and `selectable` are off and nothing else stands in the header: it has no header, and
/// a finger held on its code copies nothing.
private struct CodeBlockCopySample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log

    var body: some View {
        PantrixCodeBlock(
            PackageCode.text,
            title: "Package.swift",
            tagKey: "copied",
            onCopy: { copied in
                log(
                    copied
                        ? String(localized: "Code copied to the clipboard")
                        : String(localized: "The code could not be copied")
                )
            },
            trailing: { PantrixText(String(localized: "4 lines"), style: theme.typography.caption) }
        )
        PantrixCodeBlock(PackageCode.text, selectable: false, copyable: false, tagKey: "plain")
    }
}

/// `leading` puts the screen's own thing at the header's start, before the icon and the title: here two tabs that
/// choose between two forms of the same line, as a documentation page does for its two languages.
///
/// `textStyle` sets the code in another style than the theme's `code`: here at the size of `caption`, in the code's
/// family, for a narrow column. The `style`'s `headerLineWidth` is the width of the line under the header;
/// `headerHorizontalPadding` keeps what the header holds nearer the side than the lines are.
private struct CodeBlockTabsSample: View {
    /// The same line, in two languages.
    private static let forms = [
        (language: "Swift", code: "let orders = OrderStore()"),
        (language: "Objective-C", code: "OrderStore *orders = [OrderStore new];")
    ]

    @Environment(\.pantrixTheme) private var theme
    @State private var form = 0

    var body: some View {
        let code = Self.forms[form].code
        let type = theme.typography
        PantrixCodeBlock(
            code,
            tokens: CodeReader.tokens(of: code),
            style: PantrixCodeBlockStyle(headerLineWidth: 2, headerHorizontalPadding: theme.spacing.xs),
            textStyle: type.caption.merged(with: PantrixTextStyle(family: type.code.family)),
            tagKey: "tabs",
            leading: {
                ForEach(Self.forms.indices, id: \.self) { place in
                    PantrixButton(
                        Self.forms[place].language,
                        variant: place == form ? .soft : .text,
                        size: .small,
                        tagKey: "form_\(place)"
                    ) {
                        form = place
                    }
                }
            }
        )
    }
}

/// The block has a fill and an edge of its own: the fill is the theme's `surface`, the edge the theme's `divider`. In a
/// card that has both, `colors` makes both transparent. A colour that is given is used, and one that is not stays the
/// theme's.
///
/// `style` changes the block's geometry; only the fields it is given change. Here `horizontalPadding` is zero, so that
/// the lines start where the card's own padding ends.
private struct CodeBlockInACardSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixCard(variant: .outlined) {
            VStack(alignment: .leading, spacing: theme.spacing.sm) {
                PantrixText(String(localized: "Setup"), style: theme.typography.title)
                PantrixCodeBlock(
                    PackageCode.text,
                    tokens: CodeReader.tokens(of: PackageCode.text),
                    style: PantrixCodeBlockStyle(horizontalPadding: 0),
                    colors: PantrixCodeBlockColors(container: .clear, border: .clear),
                    tagKey: "in_a_card"
                )
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

/// The block carries no reader of a language; the app gives the tokens. For a short text with no reader the tokens can
/// be written by hand: each `PantrixCodeToken` is what a run of the line is (`PantrixCodeTokenKind`), from `start` up
/// to `end`, counted in UTF-16 units as `NSRange` counts. Here a shell command's lines are built as `PantrixCodeLine`s
/// directly: the comment `.comment`, the command `.keyword`, the action `.stringLiteral`, the option `.type`.
private struct CodeBlockHandTokensSample: View {
    private var lines: [PantrixCodeLine] {
        let comment = String(localized: "# Run the tests")
        return [
            PantrixCodeLine(comment, tokens: [PantrixCodeToken(start: 0, end: comment.utf16.count, kind: .comment)]),
            PantrixCodeLine(
                "xcodebuild test -quiet",
                tokens: [
                    PantrixCodeToken(start: 0, end: 10, kind: .keyword),
                    PantrixCodeToken(start: 11, end: 15, kind: .stringLiteral),
                    PantrixCodeToken(start: 16, end: 22, kind: .type)
                ]
            )
        ]
    }

    var body: some View {
        PantrixCodeBlock(lines: lines, language: "Shell", tagKey: "hand_tokens")
    }
}
