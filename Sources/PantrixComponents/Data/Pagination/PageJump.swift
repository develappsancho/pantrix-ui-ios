import PantrixFoundation
import SwiftUI

/// Goes to a page of a long list by its number: the words "Go to page" and, beside them, a short field the number is
/// typed in.
///
/// It stands beside a `PantrixPagination` in a table's foot, for a list of more pages than a reader steps through. The
/// return key asks for the page that was typed and empties the field for the next number, which is typed without
/// another press: the field keeps the focus. A number that is no page's is taken as the nearest page. The field takes
/// digits alone, of any script, and no more of them than the last page's number has.
///
/// ```swift
/// PantrixPageJump(pageCount: orders.pages, tagKey: "orders") { page = $0 }
/// ```
public struct PantrixPageJump: View {
    private var around = Surroundings()
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var typed = ""
    @FocusState private var isTyping: Bool
    private let pageCount: Int
    private let label: String?
    private let tagKey: String?
    private let onPageChange: (_ page: Int) -> Void

    /// - Parameters:
    ///   - pageCount: How many pages there are: the last page a number is taken as, and how many digits the field
    ///     holds.
    ///   - label: The words before the field, and its name for a screen reader: the theme's "Go to page" unless given.
    ///   - tagKey: The row's automation key: it is `PageJump_<tagKey>`, its words `Text_label` inside it, and the field
    ///     `TextField_<tagKey>_page_jump`.
    ///   - onPageChange: Told the page that was asked for, by its number, counted from one.
    public init(
        pageCount: Int,
        label: String? = nil,
        tagKey: String? = nil,
        onPageChange: @escaping (_ page: Int) -> Void
    ) {
        // What a list of nothing has is one empty page.
        self.pageCount = max(1, pageCount)
        self.label = label
        self.tagKey = tagKey
        self.onPageChange = onPageChange
    }

    public var body: some View {
        let words = label ?? around.theme.strings.goToPage
        let tag = around.tag("PageJump", tagKey)
        WordsBesideAControl(words: words, tag: tag) {
            PantrixTextField(
                text: $typed,
                maxLength: longest,
                // The limit is no rule the reader has to follow: it keeps the number in the field, and is not counted.
                showCharacterCount: false,
                inputTransformation: PantrixInputTransformation { $0.filter { Self.digit($0) != nil } },
                accessibilityLabel: words,
                tagKey: tagKey.map { derivedTagKey($0, part: "page_jump") }
            )
            .numberKeyboard(withReturnKey: true)
            .submitLabel(.go)
            .focused($isTyping)
            .onSubmit {
                go(tag)
                // The system's field lets the focus go with the return key.
                isTyping = true
            }
            .frame(width: width)
            .reported(as: "PageJump", tag: tag, itself: "select")
        }
    }

    private var longest: Int { "\(pageCount)".count }

    private func go(_ tag: String?) {
        guard let number = Self.page(typed) else { return }
        let page = min(max(1, number), pageCount)
        typed = ""
        around.track("PageJump", "select", tag: tag, props: ["page": "\(page)"])
        onPageChange(page)
    }

    /// How wide the field of a page's number is: the room at each end of its box and, between them, as many of the
    /// widest digit as the last page's number has and one more, which is where the caret stands after the last. It is
    /// no narrower than a finger needs, or than it is tall.
    private var width: CGFloat {
        let theme = around.theme
        let box = theme.style(PantrixTextFieldStyle.self)
        let type = theme.typography[box.textRole ?? .body]
        // The Western digits and the language's own: both are typed, and one may be wider than the other.
        let widest =
            Set("0123456789" + theme.strings.digits).map {
                measured(String($0), in: type, width: .infinity, typeSize).width
            }.max() ?? 0
        let number = (widest * CGFloat(longest + 1)).rounded(.up)
        return max(number + (box.horizontalPadding ?? 0) * 2, theme.platform.minTouchTarget, box.height ?? 0)
    }

    private static func digit(_ sign: Character) -> Int? { sign.wholeNumberValue.flatMap { $0 < 10 ? $0 : nil } }

    /// The number a text is, in any script's digits, or nil where nothing is typed. One too large to count with is past
    /// every last page all the same.
    static func page(_ typed: String) -> Int? {
        let digits = typed.compactMap(digit)
        guard !digits.isEmpty else { return nil }
        return digits.reduce(0) { min($0 * 10 + $1, Int(Int32.max)) }
    }
}
