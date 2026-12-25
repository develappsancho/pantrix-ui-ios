import PantrixComponents
import PantrixFoundation
import SwiftUI

/// Slides one beside another, one of them on screen: featured items, a picture gallery, a step-by-step introduction. A
/// swipe turns the slide; the dots under it say where the carousel is.
///
/// Which slide is on screen is the screen's state: the carousel is given a binding to the slide's index
/// (`currentPage`), and a swipe writes there where it ended. The buttons, the dots and the arrow keys turn nothing by
/// themselves; they write the slide that is asked for.
///
/// - **Indicators.** Dots under the slides, a count ("2 / 4") or nothing: `PantrixCarouselStyle.indicator`. In a
///   carousel of more than ten slides a count stands in the dots' place.
/// - **Previous and next buttons.** They show while a pointer is over the carousel, on an iPad with a mouse or a
///   trackpad, and while the keyboard's focus is on the slides or on the buttons themselves; for a finger a swipe is
///   enough. `PantrixCarouselStyle.controls` shows them always or never.
/// - **Neighbouring slides.** With `peek` the edges of the slides at the two sides show: what a swipe will bring is
///   already in sight.
/// - **Slides that go round.** With `loop` the first comes after the last.
/// - **Turning by itself.** With `autoAdvanceMillis` the carousel turns by itself; it waits while the reader holds a
///   slide, while a pointer is over it and while a keyboard's focus is in it. The button beside the dots stops it and
///   starts it again. Where the theme's motion is reduced it does not turn by itself.
/// - **Over the slide.** `PantrixCarouselPlacement.overlaid` puts the buttons and the dots over the slide, on a fill of
///   their own: in a gallery they take no room.
/// - **Height.** In a carousel given a height, the slides fill the room the dots leave. A carousel given none is as
///   tall as the slide on screen, and its height changes without a jump on the way from one slide to another.
/// - **Keyboard.** The slides are one stop: the arrow keys turn them, and Home and End go to the first and the last. A
///   text field in a slide keeps its own arrows.
/// - **Touch.** For a finger the dots are one target: its left half goes one slide back and its right half one slide
///   forward; in a right-to-left layout the halves change places. A pointer presses the dot of the slide it goes to.
/// - **VoiceOver.** It says where the carousel is at every change: "Slide 2 of 4". A carousel that turns by itself does
///   not break in at every turn.
enum CarouselSamples: DemoSamples {
    static let api = [
        "PantrixCarousel", "PantrixCarouselStyle", "PantrixCarouselIndicator", "PantrixCarouselControls",
        "PantrixCarouselPlacement", "PantrixCarouselColors"
    ]

    static let examples = [
        DemoExample("Featured: with dots") { CarouselFeaturedSample() },
        DemoExample("Cards whose neighbours show, with a count and buttons") { CarouselOffersSample() },
        DemoExample("An introduction that goes on by its own button") { CarouselIntroductionSample() },
        DemoExample("On a fill") { CarouselOnAFillSample() },
        DemoExample("A gallery that goes round by itself") { CarouselGallerySample() },
        DemoExample("Slides of different heights") { CarouselNotesSample() },
        DemoExample("In its own colours") { CarouselOwnColorsSample() }
    ]
}

/// Its plainest form: four slides with dots under them. The slide's index is the screen's state: the carousel is given
/// a binding to it with `currentPage`, and writes the new one there when a swipe ends. The line below reads the same
/// state.
///
/// The height was given to the carousel (`.frame(height: 180)`): the slides fill the room the dots leave. On an iPad
/// the previous and next buttons show at the two sides of the dots as well, while a pointer is over the carousel; for a
/// finger a swipe is enough.
private struct CarouselFeaturedSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var slide = 0

    var body: some View {
        PantrixCarousel(
            pageCount: CarouselSlide.titles.count,
            currentPage: $slide,
            accessibilityLabel: String(localized: "Featured"),
            tagKey: "featured"
        ) { index in
            CarouselSlide(index: index)
        }
        .frame(height: 180)
        PantrixText(
            String(localized: "On screen: \(CarouselSlide.titles[slide])"),
            color: theme.colors.textSecondary
        )
    }
}

/// A slide: a card in one of the theme's pale fills, with its name in the middle.
private struct CarouselSlide: View {
    @Environment(\.pantrixTheme) private var theme
    let index: Int

    static var titles: [String] {
        [
            String(localized: "New arrivals"),
            String(localized: "Pick of the week"),
            String(localized: "On sale"),
            String(localized: "Last chance")
        ]
    }

    var body: some View {
        let colors = theme.colors
        let roles = [colors.info, colors.success, colors.warning, colors.danger]
        PantrixSurface(color: roles[index % roles.count].container) {
            PantrixText(Self.titles[index], style: theme.typography.title)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

/// With `peek: 24` a slide's neighbours show at its two sides: what a swipe will bring is already in sight. `indicator:
/// .count` writes a count in place of the dots; `controls: .always` shows the buttons on a phone too.
private struct CarouselOffersSample: View {
    @State private var slide = 1

    var body: some View {
        PantrixCarousel(
            pageCount: CarouselSlide.titles.count,
            currentPage: $slide,
            accessibilityLabel: String(localized: "Offers"),
            style: PantrixCarouselStyle(peek: 24, indicator: .count, controls: .always),
            tagKey: "offers"
        ) { index in
            CarouselSlide(index: index).frame(height: 96)
        }
    }
}

/// An introduction that cannot be swiped: `swipeEnabled: false`, with the indicator and the buttons off too. A finger
/// turns nothing on it; the steps go on with "Continue". Which step it is on is the screen's own state; the button adds
/// one to it, and the carousel turns there.
///
/// The indicator is written in full, `PantrixCarouselIndicator.none`: a bare `.none` is Swift's nil there, and leaves
/// the indicator to the theme.
private struct CarouselIntroductionSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var step = 0

    private var steps: [String] {
        [
            String(localized: "Welcome to Pantrix. This introduction takes three steps."),
            String(localized: "The components speak the same design language on every platform."),
            String(localized: "You are ready: you can go back to the list of components and open one.")
        ]
    }

    var body: some View {
        let isLast = step == steps.count - 1
        PantrixCarousel(
            pageCount: steps.count,
            currentPage: $step,
            accessibilityLabel: String(localized: "Introduction"),
            swipeEnabled: false,
            style: PantrixCarouselStyle(indicator: PantrixCarouselIndicator.none, controls: .never),
            tagKey: "introduction"
        ) { index in
            PantrixSurface(border: theme.colors.divider) {
                PantrixText(steps[index])
                    .padding(theme.spacing.lg)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        HStack(spacing: theme.spacing.md) {
            PantrixButton(
                isLast ? String(localized: "Start over") : String(localized: "Continue"),
                variant: .soft,
                size: .small,
                tagKey: "introduction_next"
            ) {
                step = isLast ? 0 : step + 1
            }
            PantrixText(
                String(localized: "Step \(step + 1) of \(steps.count)"),
                color: theme.colors.textSecondary
            )
        }
    }
}

/// A carousel on a fill that is not one of the theme's grounds. No colour was given: the fill says what colour is
/// written on it. The dot of the slide on screen and the buttons are in that colour, and the other dots in a share of
/// it.
private struct CarouselOnAFillSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var slide = 0

    var body: some View {
        PantrixSurface(color: theme.colors.primary.color) {
            PantrixCarousel(
                pageCount: 3,
                currentPage: $slide,
                accessibilityLabel: String(localized: "On a fill"),
                style: PantrixCarouselStyle(controls: .always),
                tagKey: "filled"
            ) { index in
                CarouselSlide(index: index).frame(height: 72)
            }
            .padding(theme.spacing.md)
        }
    }
}

/// Like a picture gallery: with `loop` the slides go round, and with `autoAdvanceMillis` the carousel turns by itself
/// every six seconds. `placement: .overlaid` puts the buttons and the dots over the slide, on the carousel's own fill
/// (dark in the light theme, light in the dark one); they take no room.
///
/// The button beside the dots stops the turning and starts it again. While a slide is held, while a pointer is over the
/// carousel and while a keyboard's focus is in it, the carousel waits by itself.
private struct CarouselGallerySample: View {
    @State private var slide = 0

    var body: some View {
        PantrixCarousel(
            pageCount: CarouselSlide.titles.count,
            currentPage: $slide,
            accessibilityLabel: String(localized: "Gallery"),
            loop: true,
            autoAdvanceMillis: 6000,
            style: PantrixCarouselStyle(controls: .always, placement: .overlaid),
            tagKey: "gallery"
        ) { index in
            CarouselSlide(index: index)
        }
        .frame(height: 200)
    }
}

/// The slides differ in height, and the carousel was given no height. The carousel is as tall as the slide on screen;
/// on the way from one slide to another its height changes along with it, without a jump. The line below shows this: it
/// moves down and up with the slide.
private struct CarouselNotesSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var slide = 0

    private var notes: [String] {
        [
            String(localized: "A short note."),
            String(
                localized: """
                    A longer note: it runs to several lines, because it has more to say. As the carousel comes to this \
                    slide, its height grows gradually too; the line below moves down.
                    """
            ),
            String(localized: "A medium-sized note: it takes about two lines and is shorter than the one before.")
        ]
    }

    var body: some View {
        PantrixCarousel(
            pageCount: notes.count,
            currentPage: $slide,
            accessibilityLabel: String(localized: "Notes"),
            loop: true,
            tagKey: "notes"
        ) { index in
            PantrixSurface(border: theme.colors.divider) {
                PantrixText(notes[index])
                    .padding(theme.spacing.lg)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        PantrixText(
            String(localized: "This line moves with the height of the slides."),
            color: theme.colors.textSecondary
        )
    }
}

/// In its own colours: `PantrixCarouselColors` paints the dots, the dots' track, the buttons and the fill behind them
/// over a slide. Here the dots are in the colour of success, not the brand's; every colour not given is the theme's.
private struct CarouselOwnColorsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var slide = 0

    var body: some View {
        let success = theme.colors.success
        PantrixCarousel(
            pageCount: CarouselSlide.titles.count,
            currentPage: $slide,
            accessibilityLabel: String(localized: "Featured"),
            colors: PantrixCarouselColors(
                indicator: success.color,
                indicatorTrack: success.container,
                control: success.color
            ),
            tagKey: "green"
        ) { index in
            CarouselSlide(index: index)
        }
        .frame(height: 160)
    }
}
