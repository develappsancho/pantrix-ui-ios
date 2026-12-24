import PantrixComponents
import PantrixFoundation
import SwiftUI

/// Sections whose content folds away under their headers, so that a long page can be read a part at a time.
///
/// Which sections are open is the screen's state: the accordion is given a binding to the keys of the open sections
/// (`expanded`), and when a header is pressed it writes the new set into it. It keeps nothing by itself. That is what
/// lets a screen open the section a link points at, or close everything from a button of its own.
///
/// - **Three variants.** `variant` says how the sections are told apart: `.plain` puts a line between them, `.bordered`
///   puts one edge around them all, `.separated` makes each section a card of its own.
/// - **One section or many.** Any number of sections stay open at once; with `singleExpanded`, opening one closes the
///   one that was open.
/// - **The parts of a header.** The header of a `PantrixAccordionSection` has its `title`, with `subtitle` under it,
///   `icon` before it and `trailing` at its end. `trailing` is a part of the header's button and is read with it: a
///   count, a badge; a control of its own does not belong there.
/// - **Keys.** Each section's `key` is the same in every language, and no two sections of an accordion have one key.
/// - **A closed section is not built.** A section's content is there only while the section is open, and a `@State`
///   inside it starts anew when the section is opened again. What is to stay is kept in the screen's state.
/// - **Disabled.** `.disabled(true)` on the accordion keeps every header from being pressed, and a section's own
///   `enabled: false` only that section's; open or closed, the section stays as it is.
/// - **Screen reader.** A header is a button and a heading that carries its section's name, and VoiceOver hears with it
///   whether the section is expanded or collapsed. The chevron is a picture of that, and is not read.
/// - **Size.** A header is a row of a list, at least 44 points tall, and grows with a long title and with Dynamic Type.
///   The corners are the card's.
/// - **Colour.** `PantrixAccordionColors` gives the fill, the text's colour and the lines. The variants that have no
///   fill stand on what is behind them: on a fill, they are written in the colour that fill gives what stands on it.
/// - **Automation.** With `tagKey` the accordion is `Accordion_<tagKey>`, a header in it
///   `Accordion_<tagKey>.Header_<key>` and what it opens `Accordion_<tagKey>.Content_<key>`. A press is reported as
///   `expand` or `collapse`, with the section's key.
enum AccordionSamples: DemoSamples {
    static let api = [
        "PantrixAccordion", "PantrixAccordionSection", "PantrixAccordionVariant", "PantrixAccordionStyle",
        "PantrixAccordionColors"
    ]

    static let examples = [
        DemoExample("Frequently asked questions: a line between them") { AccordionQuestionsSample() },
        DemoExample("Inside one edge, with a count at a header's end") { AccordionOrdersSample() },
        DemoExample("Each section a card, only one open at a time") { AccordionSettingsSample() },
        DemoExample("A section that closes keeps what was typed") { AccordionRemembersSample() },
        DemoExample("Opening and closing from outside") { AccordionControlledSample() },
        DemoExample("All disabled") { AccordionDisabledSample() },
        DemoExample("In its own colours") { AccordionOwnColorsSample() },
        DemoExample("On a fill") { AccordionOnAFillSample() },
        DemoExample("In its own style") { AccordionOwnStyleSample() }
    ]
}

/// The plainest form, questions and answers. The keys of the open sections are the screen's `@State`; the accordion
/// takes a binding to them as `expanded` and, when a header is pressed, writes the new set into it. Any number of
/// sections stay open at once.
///
/// No variant is given: `.plain`, a line between the sections and nothing around them. A long title that does not fit
/// on one line runs onto a second, and the header grows with it. The last section's `enabled` is false: it cannot be
/// pressed, is written in the disabled text's colour and stays closed.
private struct AccordionQuestionsSample: View {
    @State private var open: Set = ["delivery"]

    var body: some View {
        PantrixAccordion(sections: questions, expanded: $open, tagKey: "faq")
    }

    private var questions: [PantrixAccordionSection] {
        [
            PantrixAccordionSection(key: "delivery", title: String(localized: "When will my order arrive?")) {
                PantrixText(
                    String(
                        localized: "Within two working days. Orders placed before noon are delivered the next day."
                    )
                )
            },
            PantrixAccordionSection(key: "returns", title: String(localized: "How do I return an item?")) {
                PantrixText(String(localized: "Within thirty days, in its box. Shipping is on us."))
            },
            PantrixAccordionSection(
                key: "gift",
                title: String(
                    localized: "Can I have my order gift-wrapped, and can I have a note put inside the parcel?"
                )
            ) {
                PantrixText(String(localized: "Yes. Tick the gift-wrap option at checkout."))
            },
            PantrixAccordionSection(
                key: "invoice",
                title: String(localized: "Company invoice"),
                subtitle: String(localized: "Coming soon"),
                enabled: false
            ) {
                PantrixText(String(localized: "Not available yet."))
            }
        ]
    }
}

/// `.bordered` puts the sections inside one edge; there is still a line between them.
///
/// The `icon` before the title is drawn in the title's colour, and VoiceOver passes over it. The count at the header's
/// end is given with `trailing`: it stands between the title and the chevron, is a part of the header's button, and
/// VoiceOver reads it with the title. Here it is written in small type and is given no colour.
private struct AccordionOrdersSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var open: Set = ["open"]

    var body: some View {
        PantrixAccordion(
            sections: [
                PantrixAccordionSection(key: "open", title: String(localized: "Open orders"), icon: .folder) {
                    PantrixText(String(localized: "SIP-2026-0914 · On its way"))
                    PantrixText(String(localized: "SIP-2026-0921 · Preparing"))
                } trailing: {
                    PantrixText(theme.strings.number(2), style: theme.typography.footnote)
                },
                PantrixAccordionSection(key: "past", title: String(localized: "Past orders"), icon: .calendar) {
                    PantrixText(String(localized: "Last order: 12 September"))
                } trailing: {
                    PantrixText(theme.strings.number(14), style: theme.typography.footnote)
                }
            ],
            expanded: $open,
            variant: .bordered,
            tagKey: "orders"
        )
    }
}

/// `.separated` makes each section a card of its own, with a gap between them. With `singleExpanded` only one section
/// stays open at a time: opening one closes the one that was open. It is for pages where two open sections would push
/// the rest off the screen.
///
/// `subtitle` is the second line, under the title, and gives the section's summary: flip the switches, and the subtitle
/// of "Notifications" changes between "On" and "Off".
private struct AccordionSettingsSample: View {
    @State private var open: Set = ["notifications"]
    @State private var hasEmail = true
    @State private var hasPush = false

    var body: some View {
        PantrixAccordion(
            sections: [
                PantrixAccordionSection(
                    key: "notifications",
                    title: String(localized: "Notifications"),
                    subtitle: hasEmail || hasPush ? String(localized: "On") : String(localized: "Off"),
                    icon: .star
                ) {
                    PantrixSwitchButton(checked: $hasEmail, label: String(localized: "Email"), tagKey: "email")
                    PantrixSwitchButton(checked: $hasPush, label: String(localized: "Push"), tagKey: "push")
                },
                PantrixAccordionSection(
                    key: "account",
                    title: String(localized: "Account"),
                    subtitle: "ada@example.com",
                    icon: .person
                ) {
                    PantrixText(String(localized: "Member since 2024"))
                }
            ],
            expanded: $open,
            variant: .separated,
            singleExpanded: true,
            tagKey: "settings"
        )
    }
}

/// A closed section's content is not built at all: when the section closes the field leaves the screen, and what a view
/// inside it kept in a `@State` of its own is gone. The text stays because it is not the field's: it is the screen's
/// state, beside the set of open sections, and the field is given a binding to it.
///
/// Type something into the "Delivery note" section, close the section and open it again: what you typed is there.
private struct AccordionRemembersSample: View {
    @State private var open: Set = ["note"]
    @State private var note = ""

    var body: some View {
        PantrixAccordion(
            sections: [
                PantrixAccordionSection(key: "note", title: String(localized: "Delivery note")) {
                    PantrixTextField(
                        text: $note,
                        label: String(localized: "Note for the courier"),
                        placeholder: String(localized: "The doorbell does not work, please knock"),
                        tagKey: "accordion_note"
                    )
                },
                PantrixAccordionSection(key: "address", title: String(localized: "Delivery address")) {
                    PantrixText(String(localized: "Pantrix A.Ş., Maslak, İstanbul"))
                }
            ],
            expanded: $open,
            variant: .bordered,
            tagKey: "remembers"
        )
    }
}

/// Since the open sections are the screen's state, they change from outside the accordion too. The two buttons above
/// press no header; they only change the set: one puts every key into it, the other empties it. The accordion draws the
/// new set.
private struct AccordionControlledSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var open: Set<String> = []

    var body: some View {
        FlowRow(spacing: theme.spacing.sm) {
            PantrixButton(
                String(localized: "Open all"),
                variant: .outline,
                size: .small,
                tagKey: "accordion_open_all"
            ) {
                open = ["monday", "tuesday", "wednesday"]
            }
            PantrixButton(String(localized: "Close all"), variant: .text, size: .small, tagKey: "accordion_close_all") {
                open = []
            }
        }
        PantrixAccordion(
            sections: [
                PantrixAccordionSection(key: "monday", title: String(localized: "Monday")) {
                    PantrixText(String(localized: "09:00 Weekly planning"))
                },
                PantrixAccordionSection(key: "tuesday", title: String(localized: "Tuesday")) {
                    PantrixText(String(localized: "14:00 Design review"))
                },
                PantrixAccordionSection(key: "wednesday", title: String(localized: "Wednesday")) {
                    PantrixText(String(localized: "No meetings"))
                }
            ],
            expanded: $open,
            variant: .bordered,
            tagKey: "week"
        )
    }
}

/// With `.disabled(true)` no header can be pressed and every section is held as it is: an open one stays open and a
/// closed one closed. The headers are written in the disabled text's colour. SwiftUI disables the controls in an open
/// section along with them; a section's own `enabled: false` stops that section's header alone.
private struct AccordionDisabledSample: View {
    var body: some View {
        PantrixAccordion(
            sections: [
                PantrixAccordionSection(
                    key: "summary",
                    title: String(localized: "Order summary"),
                    subtitle: String(localized: "Confirmed")
                ) {
                    PantrixText(String(localized: "The order is confirmed; it can no longer be changed."))
                },
                PantrixAccordionSection(key: "payment", title: String(localized: "Payment")) {
                    PantrixText(String(localized: "Paid by card"))
                }
            ],
            expanded: .constant(["summary"]),
            variant: .bordered,
            tagKey: "locked"
        )
        .disabled(true)
    }
}

/// `colors` gives the accordion the colours set there in place of the theme's: here, cards in a colour the theme does
/// not have. The fill is given with `container`; the headers and the content take the `content` colour, and the line is
/// given separately, with `divider`. A colour that is left out stays the theme's.
private struct AccordionOwnColorsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var open: Set = ["plan"]

    var body: some View {
        let own = theme.ownColor
        PantrixAccordion(
            sections: [
                PantrixAccordionSection(
                    key: "plan",
                    title: String(localized: "Plan"),
                    subtitle: String(localized: "Team")
                ) {
                    PantrixText(String(localized: "Up to ten users, billed monthly."))
                },
                PantrixAccordionSection(key: "usage", title: String(localized: "Usage")) {
                    PantrixText(String(localized: "48.2 million requests this month"))
                }
            ],
            expanded: $open,
            variant: .separated,
            colors: PantrixAccordionColors(container: own.container, content: own.onContainer, divider: own.color),
            tagKey: "own"
        )
    }
}

/// The `.plain` and `.bordered` variants have no fill of their own: they stand on what is behind them. Here the
/// accordion is inside a surface painted with a role's fill, and is given no colours: the titles, the subtitle and the
/// chevron are written in the colour that fill gives what stands on it, and the lines are drawn in a share of that
/// colour. The theme's line would not read on this fill.
private struct AccordionOnAFillSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var open: Set = ["shipping"]

    var body: some View {
        PantrixSurface(color: theme.colors.primary.container) {
            PantrixAccordion(
                sections: [
                    PantrixAccordionSection(
                        key: "shipping",
                        title: String(localized: "Shipping"),
                        subtitle: String(localized: "Free"),
                        icon: .inbox
                    ) {
                        PantrixText(String(localized: "Ships tomorrow before noon."))
                    },
                    PantrixAccordionSection(key: "warranty", title: String(localized: "Warranty")) {
                        PantrixText(String(localized: "Two years"))
                    }
                ],
                expanded: $open,
                tagKey: "on_a_fill"
            )
            .padding(theme.spacing.sm)
        }
    }
}

/// `style` changes the accordion's geometry; only the fields that are given change, and the rest comes from the theme's
/// style. Here the header's least height is set to 64 points and the gap between the cards to 16; the corners are not a
/// step of the brand's shape scale but a fixed 20 points: `.fixed(.rounded(20))`.
private struct AccordionOwnStyleSample: View {
    @State private var open: Set = ["first"]

    var body: some View {
        PantrixAccordion(
            sections: [
                PantrixAccordionSection(key: "first", title: String(localized: "Step one")) {
                    PantrixText(String(localized: "Create your account."))
                },
                PantrixAccordionSection(key: "second", title: String(localized: "Step two")) {
                    PantrixText(String(localized: "Verify your email."))
                }
            ],
            expanded: $open,
            variant: .separated,
            style: PantrixAccordionStyle(shape: .fixed(.rounded(20)), headerMinHeight: 64, sectionGap: 16),
            tagKey: "own_style"
        )
    }
}
