import PantrixFoundation
import SwiftUI

/// Slides one beside another, one of them on screen: pictures, cards, the steps of an introduction.
///
/// A swipe turns them, and what is under them says where the carousel is: a dot for each slide, a count, or nothing.
/// The dots are one thing to press: before their middle for the slide before, and after it for the slide after. While a
/// pointer is used on the carousel two buttons turn the slides back and on. The arrow keys turn them, and Home and End
/// go to the first and the last.
///
/// With `autoAdvanceMillis` the carousel turns by itself. It waits while the reader holds a slide, while a pointer is
/// over it and while the keyboard's focus is in it, and has a button that stops it and lets it turn again. Where less
/// motion is asked for it does not turn by itself at all.
///
/// The slides are as tall as the slide on screen, and on the way to a taller or a lower one as tall as the way between
/// the two is far gone. A screen reader is told where the carousel is whenever that changes, as "Slide 2 of 5".
///
/// ```swift
/// PantrixCarousel(pageCount: products.count, currentPage: $shown, tagKey: "featured") { index in
///     ProductCard(products[index])
/// }
/// ```
public struct PantrixCarousel<Page: View>: View {
    private var around = Surroundings()
    @Environment(\.layoutDirection) private var direction
    @Binding private var currentPage: Int
    /// The page that is on screen.
    @State private var shown: Int?
    /// The page the carousel is on its way to, or on.
    @State private var heading: Int
    @State private var turning = CarouselTurning()
    /// The reader's own word on whether the carousel turns by itself, or nil while there is none.
    @State private var lets: Bool?
    @State private var isHeld = false
    @State private var isPointedAt = false
    @State private var hasPointer = false
    @FocusState private var holdsTheKeys: Bool
    private let ring: CarouselRing
    private let accessibilityLabel: String?
    private let swipeEnabled: Bool
    private let autoAdvanceMillis: Int
    private let style: PantrixCarouselStyle?
    private let colors: PantrixCarouselColors?
    private let tagKey: String?
    private let page: (Int) -> Page

    /// - Parameters:
    ///   - pageCount: How many slides there are.
    ///   - currentPage: The slide on screen, counted from nought. One past either end is the nearest slide. It is set
    ///     to the slide a swipe ended on, and to the one a button, the dots, a key or the carousel itself asks for.
    ///   - accessibilityLabel: What the carousel holds, for a screen reader: "Featured products".
    ///   - swipeEnabled: Whether a swipe turns the slides. An introduction that goes on by its own button turns it off.
    ///   - loop: Whether the slides go round, the last on to the first.
    ///   - autoAdvanceMillis: How long the carousel stays on a slide before it turns to the next by itself, or nought
    ///     for one that is turned by its reader alone. Long enough to read a slide in: five seconds or more.
    ///   - style: This carousel's own changes to the theme's `PantrixCarouselStyle`.
    ///   - colors: The carousel's own colours for what is under the slides, in place of the theme's.
    ///   - tagKey: The carousel's automation key: it is `Carousel_<tagKey>`, and its parts are named inside it:
    ///     `Slides_view`, `Page_<index>`, `Control_previous`, `Control_next`, `Control_pause` and `Indicator_position`.
    ///   - page: A slide, by its index.
    public init(
        pageCount: Int,
        currentPage: Binding<Int>,
        accessibilityLabel: String? = nil,
        swipeEnabled: Bool = true,
        loop: Bool = false,
        autoAdvanceMillis: Int = 0,
        style: PantrixCarouselStyle? = nil,
        colors: PantrixCarouselColors? = nil,
        tagKey: String? = nil,
        @ViewBuilder page: @escaping (_ index: Int) -> Page
    ) {
        precondition(pageCount >= 0, "A carousel has no fewer slides than none: \(pageCount)")
        precondition(autoAdvanceMillis >= 0, "A carousel stays on a slide no less than no time: \(autoAdvanceMillis)")
        let ring = CarouselRing(count: pageCount, loop: loop)
        let first = ring.page(of: min(max(0, currentPage.wrappedValue), max(0, pageCount - 1)))
        _currentPage = currentPage
        _shown = State(initialValue: first)
        _heading = State(initialValue: first)
        self.ring = ring
        self.accessibilityLabel = accessibilityLabel
        self.swipeEnabled = swipeEnabled
        self.autoAdvanceMillis = autoAdvanceMillis
        self.style = style
        self.colors = colors
        self.tagKey = tagKey
        self.page = page
    }

    public var body: some View {
        let theme = around.theme
        let resolved = theme.style(PantrixCarouselStyle.self, override: style)
        let isOverlaid = resolved.placement == .overlaid
        let look = CarouselLook(
            style: resolved,
            paint: CarouselPaint(colors, isOverlaid: isOverlaid, around: around.written, in: theme.colors),
            isOverlaid: isOverlaid,
            tag: around.tag("Carousel", tagKey)
        )
        CarouselFrame(look: look, turning: turning) {
            slides(look).layoutValue(key: CarouselPart.self, value: .slides)
            if ring.count > 1 { foot(look) }
        }
        .onHover { isOver in
            isPointedAt = isOver
            if isOver { hasPointer = true }
        }
        .onKeyPress(keys: [.leftArrow, .rightArrow, .home, .end], phases: [.down, .repeat]) { turn(by: $0.key) }
        .onChange(of: told) { _, slide in go(to: slide) }
        .onChange(of: ring) { stand(on: told) }
        .task(id: Stay(isRunning: isRunning, millis: autoAdvanceMillis, page: heading)) {
            guard isRunning, (try? await Task.sleep(for: .milliseconds(autoAdvanceMillis))) != nil else { return }
            ask(after, via: "auto")
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(accessibilityLabel ?? "")
        .checkName("Carousel", name: accessibilityLabel)
        .checkContrast("Carousel") {
            [.init("indicator on its ground", look.paint.indicator, on: look.paint.overlay ?? .clear, need: .mark)]
        }
        .pantrixTestTag(look.tag)
    }

    // MARK: Where it is

    private struct Stay: Equatable {
        let isRunning: Bool
        let millis: Int
        let page: Int
    }

    /// The slide the caller has the carousel on.
    private var told: Int { min(max(0, currentPage), max(0, ring.count - 1)) }
    /// The slide on screen, which what is under the slides says.
    private var current: Int { ring.slide(of: shown ?? heading) }
    /// The slide the carousel is on its way to, which a button goes on from.
    private var next: Int { ring.slide(of: heading) }
    /// The slide after that, and the first after the last, in a row as in a ring.
    private var after: Int { next >= ring.count - 1 ? 0 : next + 1 }

    /// The slide some steps from the one the carousel is heading for, or nil at an end of a row.
    private func beside(_ steps: Int) -> Int? {
        let slide = ring.beside(next, steps: steps)
        return slide == next ? nil : slide
    }

    /// Whether the carousel is one that turns by itself.
    private var turnsByItself: Bool {
        autoAdvanceMillis > 0 && ring.count > 1 && !around.theme.motion.reduceMotion
    }

    private var isRunning: Bool {
        turnsByItself && lets != false && !isHeld && (lets == true || !(isPointedAt || holdsTheKeys))
    }

    // MARK: What happens

    /// Asks the caller for a slide, by what the reader did.
    ///
    /// - Parameter way: More than nought for a step on, less for one back, and nought for a slide that was picked.
    private func ask(_ slide: Int, via way: String, by steps: Int = 0) {
        turning.asked = (slide, steps)
        tell(slide, via: way)
    }

    private func tell(_ slide: Int, via way: String) {
        around.track(
            "Carousel",
            "change",
            tag: around.tag("Carousel", tagKey),
            props: ["page": "\(slide)", "via": way]
        )
        currentPage = slide
    }

    private func go(to slide: Int) {
        let way = turning.asked?.slide == slide ? turning.asked?.steps ?? 0 : 0
        turning.asked = nil
        let page = ring.page(of: slide, from: shown ?? heading, by: way)
        heading = page
        withAnimation(around.theme.motion.animation(around.theme.motion.slow)) { shown = page }
    }

    /// Stands on a slide at once, as a carousel of other slides than before does.
    private func stand(on slide: Int) {
        turning.asked = nil
        heading = ring.page(of: slide)
        shown = heading
    }

    /// Tells the slide the reader left the carousel on, with a swipe, a wheel or a screen reader's gesture.
    private func rested() {
        heading = shown ?? heading
        if next != told { tell(next, via: "swipe") }
    }

    private func turn(by key: KeyEquivalent) -> KeyPress.Result {
        let on = direction == .rightToLeft ? -1 : 1
        let steps = key == .rightArrow ? on : key == .leftArrow ? -on : 0
        let slide = steps != 0 ? beside(steps) : key == .home ? 0 : max(0, ring.count - 1)
        guard let slide, slide != next else { return .ignored }
        ask(slide, via: "key", by: steps)
        return .handled
    }

    // MARK: The parts

    private func slides(_ look: CarouselLook) -> some View {
        let theme = around.theme
        return ScrollViewReader { scroll in
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(alignment: .top, spacing: look.style.pageSpacing) {
                    ForEach(0..<ring.pages, id: \.self) { index in
                        let slide = ring.slide(of: index)
                        SlideRoom(room: turning.room) { page(slide) }
                            .containerRelativeFrame(.horizontal)
                            .onGeometryChange(for: CGFloat.self, of: \.size.height) { [turning, ring] height in
                                turning.measured(slide, height, ring)
                            }
                            .accessibilityElement(children: .contain)
                            .pantrixTestTag(look.tag.map { "\($0).Page_\(slide)" })
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.viewAligned(limitBehavior: .always))
            .scrollPosition(id: $shown)
            .scrollDisabled(!swipeEnabled)
            .scrollClipDisabled()
            .contentMargins(.horizontal, look.style.peek ?? 0, for: .scrollContent)
            .onScrollGeometryChange(for: CGFloat.self) { [direction, spacing = look.style.pageSpacing ?? 0] in
                CarouselTurning.pages(in: $0, isRightToLeft: direction == .rightToLeft, spacing: spacing)
            } action: { [turning, ring] _, pages in
                turning.moved(to: pages, ring)
            }
            // A scroll keeps how far it is along as its room changes, and a slide is as wide as the room.
            .onScrollGeometryChange(for: CGFloat.self, of: \.containerSize.width) { _, _ in
                scroll.scrollTo(heading, anchor: .center)
            }
            .onScrollPhaseChange { old, new in
                isHeld = new == .tracking || new == .interacting
                if new == .idle, old != .idle { rested() }
            }
        }
        .id(ring)
        // A slide on its way to a lower one is cut at the height the slides have come to.
        .clipped()
        .focusable(interactions: .activate)
        .focused($holdsTheKeys)
        .focusEffectDisabled()
        .focusRing(
            holdsTheKeys,
            shape: .rectangle,
            color: around.ring,
            width: theme.platform.focusRingWidth,
            inset: true
        )
        .accessibilityElement(children: .contain)
        .pantrixTestTag(look.tag.map { "\($0).Slides_view" })
    }

    @ViewBuilder
    private func foot(_ look: CarouselLook) -> some View {
        let strings = around.theme.strings
        let hasControls =
            switch look.style.controls {
            case .always: true
            case .never: false
            case .withoutTouch, nil: hasPointer
            }
        if hasControls {
            control(.chevronBack, strings.previousSlide, "previous", steps: -1, look)
                .layoutValue(key: CarouselPart.self, value: .previous)
        }
        middle(look).layoutValue(key: CarouselPart.self, value: .middle)
        if hasControls {
            control(.chevronForward, strings.nextSlide, "next", steps: 1, look)
                .layoutValue(key: CarouselPart.self, value: .next)
        }
    }

    /// One of the two buttons. Over the slides one that has nowhere to go is not seen at all.
    private func control(
        _ icon: PantrixVector,
        _ name: String,
        _ key: String,
        steps: Int,
        _ look: CarouselLook
    ) -> some View {
        let slide = beside(steps)
        return button(icon, name, key, size: .small, target: around.theme.platform.minTouchTarget, look) {
            if let slide { ask(slide, via: key, by: steps) }
        }
        .disabled(slide == nil)
        .opacity(look.isOverlaid && slide == nil ? 0 : 1)
    }

    private func button(
        _ icon: PantrixVector,
        _ name: String,
        _ key: String,
        size: PantrixButtonSize,
        target: CGFloat,
        _ look: CarouselLook,
        action: @escaping () -> Void
    ) -> some View {
        let style = around.theme.style(PantrixIconButtonStyle.self)
        return IconButtonCore(
            accessibilityLabel: name,
            variant: .text,
            size: size,
            shape: .capsule,
            colors: PantrixButtonColors(
                container: size == .small ? look.paint.overlay ?? .clear : .clear,
                content: look.paint.control
            ),
            tag: look.tag.map { "\($0).Control_\(key)" },
            touchTarget: target,
            insetRing: look.isOverlaid,
            style: style,
            disabledContent: look.paint.disabledControl,
            action: action
        ) {
            PantrixIcon(icon, size: around.theme.iconSize(style[size].iconSize ?? .medium))
        }
        .environment(\.pantrixContentColor, look.paint.written)
    }

    /// The button that stops a carousel that turns by itself, where it does, and what says where the carousel is. Over
    /// the slides the two stand in one capsule of the carousel's own fill.
    @ViewBuilder
    private func middle(_ look: CarouselLook) -> some View {
        let strings = around.theme.strings
        let gap = look.style.indicatorGap ?? 0
        if turnsByItself || look.style.indicator != PantrixCarouselIndicator.none {
            HStack(spacing: gap) {
                if turnsByItself {
                    let isStopped = lets == false
                    button(
                        isStopped ? .play : .pause,
                        isStopped ? strings.playSlides : strings.pauseSlides,
                        "pause",
                        size: .extraSmall,
                        target: 0,
                        look
                    ) {
                        around.track("Carousel", isStopped ? "play" : "pause", tag: look.tag)
                        lets = isStopped
                    }
                }
                if look.style.indicator != PantrixCarouselIndicator.none {
                    CarouselPosition(current: current, count: ring.count, isQuiet: isRunning, look: look) { steps in
                        if let slide = beside(steps) { ask(slide, via: "indicator", by: steps) }
                    }
                }
            }
            .padding(.horizontal, look.isOverlaid ? gap : 0)
            .padding(.vertical, look.isOverlaid ? gap / 2 : 0)
            .background { if let overlay = look.paint.overlay { Capsule().fill(overlay) } }
        }
    }
}

/// What a carousel's parts are made with.
struct CarouselLook {
    let style: PantrixCarouselStyle
    let paint: CarouselPaint
    let isOverlaid: Bool
    let tag: String?
}

/// Where a carousel's slides are on the way between two of them, and how tall that has them be.
@Observable
@MainActor
final class CarouselTurning {
    /// How tall the slides are, once the one on screen is measured.
    private(set) var tall: CGFloat?
    @ObservationIgnored let room = CarouselRoom()
    /// The slide the carousel last asked its caller for, and the way it was asked by.
    @ObservationIgnored var asked: (slide: Int, steps: Int)?
    @ObservationIgnored private var heights: [Int: CGFloat] = [:]
    @ObservationIgnored private var pages: CGFloat?

    func measured(_ slide: Int, _ height: CGFloat, _ ring: CarouselRing) {
        heights[slide] = height
        settle(ring)
    }

    func moved(to pages: CGFloat, _ ring: CarouselRing) {
        self.pages = pages
        settle(ring)
    }

    private func settle(_ ring: CarouselRing) {
        guard let pages, ring.pages > 0 else { return }
        let from = min(max(0, Int(pages.rounded(.down))), ring.pages - 1)
        guard let start = heights[ring.slide(of: from)] else { return }
        let end = heights[ring.slide(of: min(from + 1, ring.pages - 1))] ?? start
        let now = start + (end - start) * min(1, max(0, pages - CGFloat(from)))
        if tall.map({ abs($0 - now) > 0.1 }) ?? true { tall = now }
    }

    /// How many pages a scroll is along, from the side the reading starts at.
    nonisolated static func pages(in scroll: ScrollGeometry, isRightToLeft: Bool, spacing: CGFloat) -> CGFloat {
        let insets = scroll.contentInsets
        let page = scroll.containerSize.width - insets.leading - insets.trailing + spacing
        guard page > 0 else { return 0 }
        let along =
            isRightToLeft
            ? scroll.contentSize.width + insets.trailing - scroll.containerSize.width - scroll.contentOffset.x
            : scroll.contentOffset.x + insets.leading
        return along / page
    }
}

/// Lays the parts out, and alone is drawn again as the slides' height changes.
private struct CarouselFrame<Parts: View>: View {
    let look: CarouselLook
    let turning: CarouselTurning
    @ViewBuilder let parts: Parts

    var body: some View {
        CarouselLayout(
            spacing: look.style.indicatorSpacing ?? 0,
            isOverlaid: look.isOverlaid,
            tall: turning.tall,
            room: turning.room
        ) {
            parts
        }
    }
}

/// What says where the carousel is: to a screen reader one thing, the slide's number and how many there are, which it
/// hears whenever that changes, but not while the carousel turns by itself.
private struct CarouselPosition: View {
    let current: Int
    let count: Int
    let isQuiet: Bool
    let look: CarouselLook
    let step: (Int) -> Void
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.layoutDirection) private var direction

    /// The most slides a row of dots stands for: one that long tells nothing at a glance.
    private static let mostDots = 10

    var body: some View {
        let strings = theme.strings
        let said = strings.slidePosition(current + 1, count: count)
        shown
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(said)
            .accessibilityAdjustableAction { step($0 == .increment ? 1 : -1) }
            .pantrixTestTag(look.tag.map { "\($0).Indicator_position" })
            .onChange(of: said) { if !isQuiet { announce(said, isUrgent: false) } }
    }

    @ViewBuilder
    private var shown: some View {
        if look.style.indicator == .count || count > Self.mostDots {
            PantrixText(
                "\(theme.strings.number(current + 1)) / \(theme.strings.number(count))",
                style: theme.typography.footnote,
                color: look.paint.written
            )
        } else {
            let (size, gap) = (look.style.indicatorSize ?? 0, look.style.indicatorGap ?? 0)
            let width = (size + gap) * CGFloat(count)
            HStack(spacing: 0) {
                ForEach(0..<count, id: \.self) { index in
                    Circle().fill(index == current ? look.paint.indicator : look.paint.track)
                        .frame(width: size, height: size)
                        .frame(width: size + gap, height: size + gap)
                }
            }
            .pressReach(
                min: theme.platform.minTouchTarget,
                beyond: CGSize(width: theme.platform.minTouchTarget / 2, height: theme.platform.minTouchTarget / 2)
            )
            .gesture(
                SpatialTapGesture().onEnded { tap in
                    let isAfter = tap.location.x >= width / 2
                    step(isAfter == (direction == .leftToRight) ? 1 : -1)
                }
            )
        }
    }
}
