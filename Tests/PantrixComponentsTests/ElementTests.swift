import PantrixFoundation
import PantrixTesting
import SwiftUI
import Testing

@testable import PantrixComponents

struct ElementTests {
    @Test func `a text says what it is, and one for the eye alone is not read`() async throws {
        let stage = try await Stage {
            PantrixText("Orders", role: .heading(level: 1), tagKey: "title")
            PantrixText(AttributedString("Rich"), selectable: true, tagKey: "rich")
            PantrixText("ornament", role: .decorative)
            PantrixAutoText(AttributedString("Rich and fitting"), role: .label, tagKey: "fit")
        }
        #expect(try stage.element("AutoText_fit").label == "Rich and fitting")
        #expect(try stage.element("Text_title").traits.contains(.header))
        #expect(try stage.element("Text_rich").label == "Rich")
        #expect(!stage.view.elements.contains { $0.label == "ornament" })
    }

    @Test func `a text is cut at its most lines`() async throws {
        let heights = Box<[String: CGFloat]>([:])
        let long = String(repeating: "word ", count: 80)
        let stage = try await Stage {
            PantrixText("a").sized { heights.value["one"] = $0.height }
            PantrixText(long, maxLines: 2).sized { heights.value["most"] = $0.height }
            PantrixText(long, maxLines: 1, softWrap: false).sized { heights.value["line"] = $0.height }
        }
        let one = try #require(heights.value["one"])
        #expect(abs((heights.value["most"] ?? 0) - one * 2) < 3)
        #expect(heights.value["line"] == one)
        _ = stage
    }

    @Test(arguments: [PantrixTextStyle(size: 18, lineHeight: 28), .init(size: 28, lineHeight: 34)])
    func `the room of the least lines is that of as many lines`(_ style: PantrixTextStyle) async throws {
        let heights = Box<[Int: CGFloat]>([:])
        let stage = try await Stage {
            PantrixText("a", style: style, minLines: 3).sized { heights.value[0] = $0.height }
            PantrixText("a\nb\nc", style: style, minLines: 3).sized { heights.value[1] = $0.height }
            PantrixText("a\nb\nc", style: style).sized { heights.value[2] = $0.height }
            PantrixText("a", style: style, minLines: 3, softWrap: false).sized { heights.value[3] = $0.height }
        }
        let real = try #require(heights.value[2])
        #expect(abs((heights.value[0] ?? 0) - real) < 0.5)
        #expect(abs((heights.value[1] ?? 0) - real) < 0.5)
        #expect(abs((heights.value[3] ?? 0) - real) < 0.5)
        _ = stage
    }

    @Test func `an auto text is set smaller to fit, down to its least`() throws {
        func ink(_ width: CGFloat, least: CGFloat? = nil) throws -> CGRect {
            let title = PantrixTextStyle(size: 28)
            return try #require(
                Ink {
                    PantrixTestTheme { PantrixAutoText("1 234 567", style: title, minFontSize: least) }
                        .frame(width: width, height: 40, alignment: .leading)
                }
            ).bounds
        }
        let (large, small, cut) = (try ink(300), try ink(90), try ink(90, least: 27))
        #expect(large.height > small.height + 3)
        #expect(cut.height > small.height + 3)
    }

    @Test func `a link is followed, inside the app and out of it`() async throws {
        let opened = Box<[URL]>([])
        let followed = Box(0)
        let address = try #require(URL(string: "https://example.com/privacy"))
        let stage = try await Stage {
            PantrixLink("Terms", tagKey: "terms") { followed.value += 1 }
            PantrixLink("Privacy", url: address, tagKey: "privacy")
                .environment(
                    \.openURL,
                    OpenURLAction {
                        opened.value.append($0); return .handled
                    }
                )
            PantrixLink("Gone", tagKey: "gone") { followed.value += 10 }.disabled(true)
        }
        try await stage.activate("Link_terms")
        try await stage.activate("Link_privacy")
        try? await stage.activate("Link_gone")
        #expect(followed.value == 1)
        #expect(opened.value == [address])
        #expect(stage.analytics.events.map(\.props) == [["external": "false"], ["external": "true"]])
        #expect(try stage.element("Link_terms").traits.contains(.link))
        #expect(try !stage.element("Link_terms").traits.contains(.button))
        #expect(await stage.findings.settled().isEmpty)
    }

    @Test func `an avatar writes two letters, whatever they are made of`() {
        #expect(PantrixAvatar<EmptyView>.firstLetters(of: "Ada Lovelace") == "Ad")
        #expect(PantrixAvatar<EmptyView>.firstLetters(of: "A L X") == "AL")
        #expect(PantrixAvatar<EmptyView>.firstLetters(of: "🇹🇷👩🏽‍🚀x") == "🇹🇷👩🏽‍🚀")
        #expect(PantrixAvatar<EmptyView>.firstLetters(of: "").isEmpty)
    }

    @Test func `an avatar is read by its name, or not at all`() async throws {
        let size = Box(CGSize.zero)
        let stage = try await Stage {
            PantrixAvatar(accessibilityLabel: "Ada", initials: "AL", tone: .primary, size: 64, tagKey: "ada")
                .sized { size.value = $0 }
            PantrixAvatar(accessibilityLabel: nil, icon: .person)
            PantrixAvatar(accessibilityLabel: "Photo", colors: .init(border: .red), tagKey: "photo") { Color.blue }
        }
        #expect(size.value == CGSize(width: 64, height: 64))
        #expect(try stage.element("Avatar_ada").label == "Ada")
        #expect(try stage.element("Avatar_photo").traits.contains(.image))
        #expect(await stage.findings.settled().isEmpty)
    }

    @Test func `a system symbol without a tint is drawn in the content colour`() throws {
        let ink = try #require(
            Ink { PantrixTestTheme { PantrixImage(Image(systemName: "photo")).frame(width: 60, height: 60) } }
        )
        #expect(ink.bounds.width > 50)
    }

    @Test(arguments: PantrixAvatarTone.allCases) func `an avatar's letters stand in its middle and read`(
        _ tone: PantrixAvatarTone
    ) async throws {
        let stage = try await Stage { PantrixAvatar(accessibilityLabel: "H", initials: "HH", tone: tone) }
        #expect(await stage.findings.settled().isEmpty)
        let ink = try #require(
            Ink {
                PantrixTestTheme {
                    PantrixAvatar(
                        accessibilityLabel: "H",
                        initials: "HH",
                        colors: .init(container: .white, content: .black),
                        size: 100
                    )
                }
                .frame(width: 100, height: 100)
            }
        )
        #expect(abs(ink.bounds.midX - 50) <= 1.5)
        #expect(abs(ink.bounds.midY - 50) <= 1.5)
    }

    @Test func `the caps of a shortcut are heard as one`() async throws {
        let stage = try await Stage {
            PantrixKeycaps(shortcut: PantrixShortcut("k", command: true, shift: true), tagKey: "search")
            PantrixKeycaps(shortcut: PantrixShortcut("k", command: true), size: .small, colors: .init(border: .red))
        }
        #expect(try stage.element("Keycaps_search").label == "⇧⌘K")
        #expect(await stage.findings.settled().isEmpty)
    }

    @Test func `the caps of a shortcut are as tall as each other`() throws {
        let ink = try #require(
            Ink {
                PantrixKeycaps(
                    shortcut: PantrixShortcut("k", command: true),
                    colors: .init(container: .black, border: .black, content: .black)
                )
                .padding(4)
            }
        )
        let middle = Int(ink.bounds.midX)
        func rows(_ columns: Range<Int>) -> [Int] {
            (0..<ink.height).filter { y in columns.contains { x in ink.isDark(x, y) } }
        }
        let (sign, letter) = (rows(0..<middle), rows(middle..<ink.width))
        #expect(sign.first == letter.first && sign.last == letter.last, "\(sign) \(letter)")
    }

    @Test func `a skeleton says that something loads, once for all its lines`() async throws {
        let height = Box(CGFloat.zero)
        let stage = try await Stage {
            PantrixSkeleton(tagKey: "photo").frame(width: 80, height: 80)
            PantrixSkeletonText(lines: 3, lineHeight: 10, accessibilityLabel: "Loading the text", tagKey: "text")
                .sized { height.value = $0.height }
                .pantrixSkeletonColors(.init(base: .gray))
        }
        #expect(try stage.element("Skeleton_photo").label == "Loading")
        #expect(try stage.element("SkeletonText_text").label == "Loading the text")
        #expect(stage.view.elements.count { $0.label.hasPrefix("Loading") } == 2)
        #expect(height.value == 46)
    }

    @Test func `the last line of a loading text ends before the others`() throws {
        let ink = try #require(
            Ink {
                PantrixTestTheme {
                    PantrixSkeletonText(lines: 2, lineHeight: 10, colors: .init(base: .black))
                }
                .frame(width: 100, height: 40)
            }
        )
        let widths = (0..<40).map { y in (0..<100).count { ink.isDark($0, y) } }
        #expect(Set(widths) == [0, 60, 100])
    }

    @Test func `a circle says how much there is`() async throws {
        let stage = try await Stage {
            PantrixProgressCircle(value: 30, max: 120, accessibilityLabel: "Storage", tagKey: "storage") {
                PantrixText("a quarter")
            }
        }
        #expect(try stage.element("ProgressCircle_storage").label == "Storage")
        #expect(try stage.element("ProgressCircle_storage").value == "25%")
        typealias Circle = PantrixProgressCircle<EmptyView>
        #expect(Circle.share(of: -3, in: 10) == 0)
        #expect(Circle.share(of: 30, in: 10) == 1)
        #expect(Circle.share(of: .nan, in: 10) == 0)
    }

    @Test func `a circle fills from twelve o'clock with the clock, in every language`() throws {
        for direction in [LayoutDirection.leftToRight, .rightToLeft] {
            let ink = try #require(
                Ink {
                    PantrixTestTheme {
                        PantrixProgressCircle(
                            value: 25,
                            color: .black,
                            trackColor: .white,
                            style: .init(size: 100, strokeWidth: 10)
                        )
                    }
                    .environment(\.layoutDirection, direction)
                }
            )
            #expect(ink.isDark(85, 15 + 8), "the first quarter is filled")
            #expect(!ink.isDark(15, 23), "the last is not")
            #expect(!ink.isDark(23, 80))
        }
    }

    @Test func `a picture is read by its name, and decoration is not`() async throws {
        let sizes = Box<[String: CGSize]>([:])
        let stage = try await Stage {
            PantrixImage(Image(systemName: "star"), accessibilityLabel: "A star", tint: .red, tagKey: "star")
                .frame(width: 60, height: 60)
            PantrixImage(.check, contentMode: .fill).frame(width: 40, height: 20).sized { sizes.value["fill"] = $0 }
            PantrixImage(.check, accessibilityLabel: "Done", alignment: .topLeading, tagKey: "done")
                .frame(width: 40, height: 20)
        }
        #expect(try stage.element("Image_star").label == "A star")
        #expect(try stage.element("Image_done").traits.contains(.image))
        #expect(sizes.value["fill"] == CGSize(width: 40, height: 20))
    }

    @Test func `an icon, a spinner and a divider`() async throws {
        let sizes = Box<[String: CGSize]>([:])
        let stage = try await Stage {
            PantrixIcon(.check, accessibilityLabel: "Done", size: 30, tagKey: "done")
                .sized { sizes.value["icon"] = $0 }
            PantrixSpinner(size: 24, tagKey: "wait").sized { sizes.value["spinner"] = $0 }
            PantrixDivider().sized { sizes.value["divider"] = $0 }
            PantrixDivider(orientation: .vertical, dash: PantrixDividerDash(4, gap: 2)).frame(height: 40)
            PantrixDivider(label: "or")
        }
        #expect(sizes.value["icon"] == CGSize(width: 30, height: 30))
        #expect(sizes.value["spinner"] == CGSize(width: 24, height: 24))
        #expect(sizes.value["divider"]?.width == 402)
        #expect(try stage.element("Icon_done").label == "Done")
        #expect(try stage.element("Spinner_wait").label == "Loading")
        #expect(stage.view.elements.contains { $0.label == "or" })
        #expect(await stage.findings.settled().isEmpty)
    }

    @Test func `a surface gives what stands on it its colour`() async throws {
        let seen = Heard<Color?>()
        let stage = try await Stage {
            PantrixSurface(color: PantrixColors.light.primary.color) {
                Probe { seen.append($0.pantrixContentColor) }.frame(width: 10, height: 10)
            }
        }
        #expect(seen.last == PantrixColors.light.primary.onColor)
        _ = stage
    }
}
