# Accessibility

What a screen built with Pantrix's components already has, and what the screen itself still owes VoiceOver, a keyboard
and a finger. The pages `accessibility`, `text`, `image`, `icon-button`, `building-blocks` and `diagnostics` have the
examples, and the guide `accessibility-tree` what stands in the tree for each component.

Contents: What the components do · What the screen owes · A control of the app's own · Checking · Mistakes

## What the components do

- **Touch targets.** A control takes the 44 points a finger needs, also where it is drawn smaller. The spacious
  density makes it larger, and the compact one never smaller.
- **Focus.** What has a keyboard's focus has a ring in `theme.colors.focusRing`; a touch shows none. It is 3 points
  thick instead of 2 with Increase Contrast. Under a dialog or a sheet nothing shows the focus. iOS gives the focus to
  buttons only with Full Keyboard Access on.
- **Names and states.** A control tells VoiceOver its label, its kind and its state: checked, selected, disabled,
  loading, what is wrong with it. The components' own words are in the theme's language.
- **Overlays.** VoiceOver goes into a dialog, a sheet or a menu as it opens and stays there; the title is its name.
  The escape gesture closes one that can be dismissed. A snackbar and an alert are said by themselves, after what is
  being said; in the `.danger` tone they interrupt.
- **Motion.** With Reduce Motion nothing of the library's moves.
- **Text size.** Type grows with Dynamic Type, and a control with its text.
- **Colour.** A chosen row has a tick, a link a line under it, an error its message. A chart draws patterns where
  Differentiate Without Color is on.

## What the screen owes

| What | How |
| :--- | :--- |
| A picture says what it shows | `PantrixImage(Image("cover"), accessibilityLabel: book.title)` |
| One that is decoration | `PantrixImage(Image("waves"), accessibilityLabel: nil)`, written out: it is hidden from VoiceOver. Never `""`. A `PantrixIcon` beside its word needs none |
| A button with only an icon says what it does | `PantrixIconButton(.share, accessibilityLabel: String(localized: "Share the order"), tagKey: "share")`, "Share" and not "Arrow" |
| The same name for whoever sees it | `PantrixTooltip(name) { … }` round the button: a long press and a pointer at rest show it |
| A short text that is not enough by itself | `PantrixButton(String(localized: "Edit"), accessibilityLabel: String(localized: "Edit the delivery address"), …)` |
| A heading is one | `PantrixText(title, style: theme.typography.headline, role: .heading(level: 2))`: the style alone tells VoiceOver nothing |
| A text that repeats what is beside it | `role: .decorative` |
| A line of several texts is one stop | `.accessibilityElement(children: .combine)`; for a list `PantrixListItem`, which is one by itself |
| A field has a name | `label`, or `accessibilityLabel` for a search field; a placeholder is none |
| A chart says what it shows | Its `accessibilityLabel`, a few words |
| A colour is never the only mark | A word or an icon with it |
| Nothing is cut in a large type size | `.frame(minHeight:)`, not `height`; no `maxLines` on what has to be read; `ViewThatFits` or a `VStack` for a row that gets too wide |
| What is said by itself | A `PantrixAlert` or a snackbar; anything else `AccessibilityNotification.Announcement(text).post()` |

A name says what the thing is or does, without its kind: VoiceOver adds "Button" itself. It is in the app's language,
`String(localized:)`, and never the tag.

## A control of the app's own

Built on SwiftUI, with what the library's components use:

```swift
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A star that is on or off, pressed in the 44 points a finger needs.
struct FavouriteButton: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixTestScope) private var scope
    @FocusState private var isFocused: Bool
    @Binding var isFavourite: Bool
    let name: String
    let tagKey: String

    var body: some View {
        let tag = pantrixTestTagOf("Favourite", tagKey: tagKey, scope: scope)
        let ink = isFavourite ? theme.colors.primary.color : theme.colors.textSecondary
        Button {
            isFavourite.toggle()
            theme.haptics.perform(isFavourite ? .toggleOn : .toggleOff)
            theme.analytics.track(PantrixUIEvent(component: "Favourite", action: "toggle", testTag: tag, screen: scope))
        } label: {
            PantrixIcon(isFavourite ? .starFilled : .star, size: theme.iconSizes.xl, tint: ink)
                .minTouchTarget(theme.platform.minTouchTarget)
        }
        .buttonStyle(PantrixPressIndication(shape: theme.shapes.full))
        .focused($isFocused)
        .focusRing(
            isFocused,
            shape: theme.shapes.full,
            color: theme.colors.focusRing,
            width: theme.platform.focusRingWidth
        )
        // The name stays, and the state is the trait.
        .accessibilityLabel(name)
        .accessibilityAddTraits(isFavourite ? .isSelected : [])
        .checkName("Favourite", name: name)
        .checkContrast("Favourite") { [.init("star", ink, on: .clear, need: .mark)] }
        .checkTouchTarget(min: theme.platform.minTouchTarget, beyond: .zero)
        .pantrixTestTag(tag)
    }
}
```

| Helper | What it does |
| :--- | :--- |
| `minTouchTarget(_:)` | Room for a finger round what is drawn, all of it pressed |
| `focusRing(_:shape:color:width:inset:)` | The ring while the view has the focus; `inset: true` for a row that is clipped at its edge |
| `PantrixPressIndication` | The button style: a veil while it is pressed |
| `checkName`, `checkContrast`, `checkTouchTarget` | Bring the control into the diagnostics' checks. Write them before the tag, which their findings then name |
| `pantrixTestTagOf(_:tagKey:scope:)`, `pantrixTestTag(_:)` | The tag by the library's rule. On a stack that holds controls write `.accessibilityElement(children: .contain)` before it, or its tag is written on every one of them |
| `PantrixModalLayer { … }` | Round what the app shows by its own `fullScreenCover`: the page under it knows |
| `contrastRatio(of:on:)` | Two colours' ratio: 4.5 for text, 3 for large text and for a mark |

A control that is set along a scale is one element with a value and `.accessibilityAdjustableAction`. A swipe or a
long press with no button of its own is an `.accessibilityAction(named:)` as well.

## Checking

- While the app is developed, `PantrixTheme(diagnostics: .log)` reports a blank name, colours that do not read, a
  squeezed touch target and a tag carried twice ([platform.md](platform.md)). It does not see a name that is nil, or a
  wrong one.
- In a test, `#expect(await findings.settled().isEmpty)`, and what an element says: its `label`, `value` and `traits`.
  A UI test has Apple's audit, `try app.performAccessibilityAudit()` ([testing.md](testing.md)).
- By hand, once for each screen: VoiceOver from the first element to the last, the largest accessibility type size, a
  language from the right.
- `pantrix-lint` finds `ImageWithoutDescription`, `FixedSide` and `UntaggedControl` in an app ([setup.md](setup.md)).

## Mistakes

- **`accessibilityLabel: nil` on an icon button** that is the only way to do something: VoiceOver never comes to it,
  and no test finds its tag.
- **A name that changes with the state** ("Add", then "Added") on something that is on or off: keep the name, and say
  the state as a value or as `.isSelected`.
- **`onTapGesture` on a stack** as a button: it has no trait, no focus and no name. Use a `PantrixCard(action:)`, a
  `PantrixListItem` with its action, or a `Button`.
- **A fixed height round text,** `.minimumScaleFactor`, and a type size that is held: `.dynamicTypeSize(.large)`.
- **A side that is fixed:** `Image(systemName: "chevron.right")`, `leftAnchor`, `textAlignment = .left`. They do not
  turn round in a language from the right; `chevron.forward`, `leadingAnchor` and `.natural` do. The library's own
  icons that point somewhere, `.arrowForward` among them, turn by themselves.
