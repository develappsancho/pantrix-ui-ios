import Testing

@testable import PantrixTools

struct KotlinReaderTests {
    private let button = """
        package com.pantrixui.components.elements.button

        import androidx.compose.runtime.Composable

        /** Not this: public fun Commented(a: Int) */
        @PantrixComponent(name = "Button", keywords = ["save, send"])
        @Composable
        public fun PantrixButton(
            text: String,
            onClick: () -> Unit,
            modifier: Modifier = Modifier,
            icons: Map<String, List<Int>> = emptyMap<String, List<Int>>(),
            leadingIcon: (@Composable () -> Unit)? = null, // public fun AlsoCommented()
            tagKey: String? = null
        ) {
            val said = "public fun Said(${if (a) "}" else ")"})"
        }

        internal fun hidden(a: Int): Int = a

        public fun PantrixColor.buttonColors(variant: ButtonVariant = ButtonVariant.Solid): ButtonColors = TODO()

        public val LocalButton: ProvidableCompositionLocal<String?> = compositionLocalOf { null }
        """

    @Test func `a data class's own values are public without saying so`() {
        let source = """
            package a
            public data class Colors(val primary: Color, private val hidden: Int, override val name: String, plain: Int)
            public class Clock(val now: Int, public val offset: Int)
            """
        let properties = KotlinReader.declarations(in: source).filter { $0.kind == .property }.map(\.name)
        #expect(properties == ["Colors.primary", "Clock.offset"])
    }

    @Test func `a function comes with its parameters and their defaults`() throws {
        let function = try #require(KotlinReader.declarations(in: button).first)
        #expect(function.path == "com.pantrixui.components.elements.button/PantrixButton")
        #expect(function.isComposable == true)
        #expect(function.parameters?.map(\.name) == ["text", "onClick", "modifier", "icons", "leadingIcon", "tagKey"])
        #expect(function.parameters?[1].type == "() -> Unit")
        #expect(function.parameters?[3].type == "Map<String, List<Int>>")
        #expect(function.parameters?[3].default == "emptyMap<String, List<Int>>()")
        #expect(function.parameters?[0].default == nil)
    }

    @Test func `comments, strings and what is not public are stepped over`() {
        #expect(
            KotlinReader.declarations(in: button).map(\.name) == ["PantrixButton", "buttonColors", "LocalButton"]
        )
    }

    @Test func `an extension says what it is called on`() {
        #expect(KotlinReader.declarations(in: button)[1].receiver == "PantrixColor")
    }

    @Test func `a type can be made in more ways than one`() {
        let found = KotlinReader.declarations(
            in: """
                package com.pantrixui
                public class GroupButton {
                    public val text: String?
                    public constructor(text: String, onClick: () -> Unit) {}
                    public constructor(icon: ImageVector, onClick: () -> Unit) {}
                }
                """
        )
        #expect(found.map(\.name) == ["GroupButton", "GroupButton.text", "GroupButton"])
        #expect(found.map { $0.parameters?.map(\.name) } == [["text", "onClick"], nil, ["icon", "onClick"]])
    }

    @Test func `a type comes with its constructor, its properties and what stands in it`() {
        let read = KotlinReader.declarations(
            in: """
                package a

                @Immutable
                public class ButtonStyle(
                    public val shape: ShapeSpec = ShapeSpec.Unspecified,
                    internal val hidden: Int = 0
                ) : PantrixStyle<ButtonStyle> {
                    override fun merge(other: ButtonStyle?): ButtonStyle = this

                    public fun forSize(size: ButtonSize): Int = 1

                    public companion object : PantrixStyleKey<ButtonStyle>("button") {
                        public val preset: ButtonStyle = ButtonStyle()
                    }
                }

                public class Closed private constructor(private val words: Words) {
                    public val on: String get() = words.on
                }
                """
        )
        #expect(
            read.map(\.name) == [
                "ButtonStyle", "ButtonStyle.shape", "ButtonStyle.forSize", "ButtonStyle.Companion",
                "ButtonStyle.Companion.preset", "Closed", "Closed.on"
            ]
        )
        #expect(read[0].parameters?.map(\.name) == ["shape", "hidden"])
        #expect(read[5].parameters == nil)
    }

    @Test func `an enum comes with its entries`() {
        let read = KotlinReader.declarations(
            in: """
                package a

                public enum class ButtonSize(private val step: Int) {
                    /** 24dp tall. */
                    ExtraSmall(1),

                    @Deprecated("no")
                    Small(2) { override fun more() = 1 };

                    public fun more(): Int = step
                }

                public enum class Plain { A, B }
                """
        )
        #expect(read[0].entries == ["ExtraSmall", "Small"])
        #expect(read[1].name == "ButtonSize.more")
        #expect(read[2].entries == ["A", "B"])
    }

    @Test func `a platform's half of a declaration is not a second one`() {
        #expect(KotlinReader.declarations(in: "package a\npublic actual fun currentPlatformType(): Int = 1").isEmpty)
    }
}

struct KotlinDumpTests {
    private let dump = """
        // Klib ABI Dump
        // Targets: [iosArm64, js, wasmJs]
        final enum class a/Size : kotlin/Enum<a/Size> { // a/Size|null[0]
            enum entry Small // a/Size.Small|null[0]

            final fun valueOf(kotlin/String): a/Size // a/Size.valueOf|valueOf#static(kotlin.String){}[0]
        }

        final val a/a_Size$stableprop // a/a_Size$stableprop|#static{}a_Size$stableprop[0]
        final fun a/PantrixText(kotlin/String, b/Overflow) // a/PantrixText|PantrixText(kotlin.String;b.Overflow){}[0]
        final fun a/PantrixText(kotlin/String, b/Overflow?) // a/PantrixText|PantrixText(kotlin.String;b.Overflow?){}[0]

        // Targets: [js, wasmJs]
        final val a/domFile // a/domFile|{}domFile[0]
        """

    @Test func `the dump holds the reader to every declaration`() {
        let small = KotlinDeclaration(kind: .enumeration, package: "a", name: "Size", entries: ["Small"])
        let text = KotlinDeclaration(kind: .function, package: "a", name: "PantrixText")
        #expect(KotlinDump(dump).missing(from: [small, text]).isEmpty)
        #expect(KotlinDump(dump).missing(from: [small]) == ["function a/PantrixText: 1 in the dump, 0 read"])
        #expect(KotlinDump(dump).missing(from: [text]) == ["entry a/Size.Small", "type a/Size"])
    }
}

struct KotlinWordsTests {
    private let words = KotlinWords(
        #"""
        public class PantrixStrings {
            public class Words {
                public var close: String by word("Close")
                public var long: String by word("One " + "two")
                public var monthNames: List<String> by word(ENGLISH_MONTHS)
                public var timeWords: PantrixTimeWords by word(PantrixTimeWords.English)
            }
            public companion object {
                public val Turkish: PantrixStrings = English.copy {
                    close = "Kapat"
                    monthNames = listOf("Oca", "Şub")
                }
                public val Arabic: PantrixStrings = English.copy {
                    close = "\u066A\"x"
                }
            }
        }
        private val ENGLISH_MONTHS = listOf("Jan", "Feb")
        """#
    )

    @Test func `each pack comes with the words it writes`() {
        #expect(words.packs["English"]?["close"] == .text("Close"))
        #expect(words.packs["English"]?["long"] == .text("One two"))
        #expect(words.packs["English"]?["monthNames"] == .list(["Jan", "Feb"]))
        #expect(words.packs["Turkish"] == ["close": .text("Kapat"), "monthNames": .list(["Oca", "Şub"])])
        #expect(words.packs["Arabic"] == ["close": .text("\u{066A}\"x")])
    }

    @Test func `a field whose value is no word is named`() {
        #expect(words.unread == ["timeWords"])
    }
}
