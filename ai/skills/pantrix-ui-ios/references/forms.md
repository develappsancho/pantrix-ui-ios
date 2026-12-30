# Forms and inputs

How a form holds its fields, their rules and its submission, and which input takes what. The pages `form`,
`text-field`, `text-area`, `secure-text-field`, `checkbox`, `radio-button`, `switch-button`, `segment-button`,
`select`, `multi-select`, `date-text-field`, `time-text-field`, `file-drop` and `code-editor` have every example.

Contents: A form · Which input · Text fields · Text areas · Choices · Dates and times · Files · Code · Mistakes

## A form

`PantrixFormState`, kept in `@State`, holds a form together: which field is in error, what waits while it is
submitted, what the return key does.

```swift
import PantrixComponents
import PantrixFoundation
import SwiftUI

struct SignUpForm: View {
    private enum Field { case password }

    @Environment(\.pantrixTheme) private var theme
    @State private var form = PantrixFormState()
    @State private var refused: Set<String> = []
    @FocusState private var focus: Field?
    /// Opens the account, and gives whether the address was free.
    let signUp: (_ email: String, _ password: String) async -> Bool

    var body: some View {
        let email = form.field(
            "email",
            "",
            .notBlank(String(localized: "Type your email address")),
            .matches("[^@\\s]+@[^@\\s]+\\.[^@\\s]+", String(localized: "This is not an email address")),
            .satisfies(String(localized: "This address has an account")) { [refused] in !refused.contains($0) }
        )
        let password = form.field("password", "", .minLength(8, String(localized: "Use at least 8 characters")))
        let terms = form.field("terms", false, .mustBeTrue(String(localized: "Accept the terms")))
        VStack(alignment: .leading, spacing: theme.spacing.md) {
            PantrixTextField(field: email, label: String(localized: "Email"))
                .keyboardType(.emailAddress)
                .textContentType(.emailAddress)
                .textInputAutocapitalization(.never)
                .submitLabel(.next)
                .onSubmit { focus = .password }
            PantrixSecureTextField(field: password, form: form, label: String(localized: "Password"))
                .textContentType(.newPassword)
                .submitLabel(.go)
                .focused($focus, equals: .password)
            PantrixCheckbox(field: terms, label: String(localized: "I accept the terms"))
            PantrixButton(String(localized: "Sign up"), fullWidth: true, form: form, tagKey: "sign_up") {
                Task {
                    await form.submit {
                        focus = nil
                        if await !signUp(email.value, password.value) { refused.insert(email.value) }
                    }
                }
            }
        }
        // What the server refused is a rule by now: the form is checked by it, and goes to the field.
        .onChange(of: refused) { if !form.validateAll() { form.focusFirstError() } }
    }
}
```

The form's width is its page's: `PantrixPageScaffold(width: .content)`, or a `PantrixShowcaseScaffold` for signing in
([layout.md](layout.md)).

- **Fields.** `form.field(id, initial, rules…)` gives a field, made the first time it is asked for. Ask in the `body`:
  the rules are taken anew each time, so messages follow the language and rules follow the screen's state. The `id` is
  the field's name in the form and the automation key of the component bound to it, which takes no `tagKey`:
  `TextField_email`.
- **Optional values.** What starts with nothing chosen says its type: `form.field("country", String?.none, …)`,
  `form.field("birthday", PantrixDate?.none, …)`.
- **When an error shows.** Not while a person writes for the first time: once the field is left, or the form is
  submitted. From then on it is checked at every change.
- **Submitting.** `PantrixButton(form:)` checks the form at the press; where something is wrong it goes to the first
  field in error and `action` does not run. `await form.submit { … }` in the action holds `isSubmitting` while the
  closure runs: the button shows that it is loading and takes no second press. Without `form.submit` there is no
  loading. An error the closure throws comes out of `submit`.
- **The return key.** A field of one line given `form:` submits it, with the work of the button given the form. Give
  it to the last field that is typed in; the others move on with SwiftUI's `submitLabel(.next)`, `onSubmit` and
  `focused`.
- **A button of another kind.** `.registerSubmit(for: form) { send() }` on the form's view says what the return key
  does where no `PantrixButton` is given the form.

| Rule | Holds | For |
| :--- | :--- | :--- |
| `.notBlank(message)` | Something but spaces is written | `String` |
| `.minLength(n, message)`, `.maxLength(n, message)` | At least so many characters, the spaces at its ends aside; at most so many | `String` |
| `.matches(pattern, message)` | The whole text fits a regular expression, as `NSRegularExpression` writes one | `String` |
| `.required(message)` | Something is chosen, a whole date is typed | An optional |
| `.mustBeTrue(message)` | The box is checked | `Bool` |
| `.satisfies(message) { … }` | A condition of the app's own | Any |

They are tried in turn, and the first that fails gives the error. `PantrixRule { value in … }` gives a message or nil
itself.

- **By hand.** `validateAll()`, `focusFirstError()`, `isValid` (shows nothing), `reset()` (every field back to its
  first value), `field.reset(value)` for a value from a server, untouched and with no error.
- **What is not bound**, a `PantrixSegmentButton` or a view of the app's own: give it `Bindable(slot).value` as its
  binding, `slot.id` as its `tagKey` and `.pantrixFormField(slot)`, so that a submit finds it. Write `slot.error`
  under it, and call `slot.onFocusLost()` once the person has chosen or has left it.

## Which input

All of these but the last three have an initializer that takes a `field`.

| Value | Component | The field's value |
| :--- | :--- | :--- |
| A line of text | `PantrixTextField`; with the label in the box `PantrixFilledTextField` | `String` |
| A comment, a message, a note | `PantrixTextArea`, `PantrixFilledTextArea` | `String` |
| A password, a PIN | `PantrixSecureTextField`, `PantrixFilledSecureTextField` | `String` |
| Text that gets smaller to fit its box: an amount, an IBAN | `PantrixAutoResizeTextField`, `PantrixFilledAutoResizeTextField` | `String` |
| Yes or no, taken with the form: a consent | `PantrixCheckbox` | `Bool` |
| On or off, taken at once: a setting | `PantrixSwitchButton` | `Bool` |
| One of a few, all in view | `PantrixRadioGroup` | `Value` or `Value?` |
| One of a list | `PantrixSelect` | `Value?`, and no other |
| Several of a list | `PantrixMultiSelect` | `Set<Value>` |
| A day, a time | `PantrixDateTextField`, `PantrixTimeTextField`; `PantrixDateFilledTextField`, `PantrixTimeFilledTextField` | `PantrixDate?`, `PantrixTime?` |
| One of two to five that changes the screen at once | `PantrixSegmentButton` | Not bound |
| Files | `PantrixFileDrop` | Not bound |
| Code, a config file, a query | `PantrixCodeEditor` | Not bound |

## Text fields

- **Two initializers.** `text:` takes a `Binding<String>` and shows `error: true` with the message in
  `supportingText`; `field:` takes the message from the form, over `supportingText`. A view model that is
  `@Observable` gives its binding by `@Bindable`.
- **The keyboard is SwiftUI's**, by modifiers after the field: `keyboardType`, `textContentType`, `submitLabel`,
  `onSubmit`, `textInputAutocapitalization`, `autocorrectionDisabled`, `focused`.
- **Numbers.** `.numberKeyboard(decimal:withReturnKey:)`. iOS's number pads have no return key: a field that submits
  or moves on with one asks for `withReturnKey: true`.
- **Names.** `label` stays over the box and is the field's name for VoiceOver. A field without one, a search, takes
  `accessibilityLabel`. `placeholder` is no label.
- **`maxLength`** turns down an edit that would pass it, whole, and counts under the box; as a rule, `.maxLength` lets
  it be typed and says that it is too long.
- **`prefix` and `suffix`** are words beside the text that are not part of it: `https://`, `kg`. Only a
  `PantrixTextField` of one line has them. A unit is never a `PantrixText` in `trailingIcon`.
- **`inputTransformation`** changes what is typed (`.init { $0.filter(\.isNumber) }`); **`outputTransformation`** only
  how it is shown, a card's number in groups of four.
- **`optional` and `required`** write the word beside the label. They hold nobody to it: the form's rule does.
- **Label beside the box, count at the label:** `PantrixTextFieldStyle(labelPlacement: .start, labelWidth: …)` and
  `PantrixTextFieldStyle(countPlacement: .label)`.
- **The keyboard over the content.** A `ScrollView`, and `PantrixPageScaffold` is one, brings the focused field with
  its message into view by itself. `.clearFocusOnTap()` on the screen's root puts the keyboard away at a tap beside
  the fields; a sheet that holds fields needs its own.

## Text areas

- **Lines.** As tall as `minLines` (3), growing to `maxLines` (8), then scrolling. A height of the app's own is
  `maxLines: .max` with `.frame(height:)`.
- **Return is a new line,** always. `onSubmit`, or the `form` of a bound area, is `⌘↩` on an attached keyboard: the
  screen needs a button that sends as well.
- **A soft limit.** `maxLength` may be passed (`overLimit: .allow`, the default): the field says how far past, is in
  error, and a form it is bound to is not submitted unless the area is disabled. `.block` stops at it, as a text field
  does.

```swift
struct CommentBox: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var comment = ""
    let send: (String) -> Void

    private var canSend: Bool { !comment.isEmpty && comment.count <= 500 }

    var body: some View {
        VStack(alignment: .trailing, spacing: theme.spacing.sm) {
            PantrixTextArea(
                text: $comment,
                label: String(localized: "Comment"),
                maxLength: 500,
                tagKey: "comment",
                onSubmit: { if canSend { send(comment) } }
            )
            PantrixButton(String(localized: "Send"), tagKey: "send") { send(comment) }.disabled(!canSend)
        }
    }
}
```

## Choices

- **A select.** `PantrixSelectOption(value:label:icon:group:supportingText:tagKey:)`; the options of a `group` are
  given one after another. `searchable: true` for a long list, `loading: true` while options are read,
  `presentation: .adaptive` for a sheet in a narrow window. `footer` is a note under the list, `empty` what it says
  with no rows, `trailing` a note in the box after the choice. A list wider than its box is
  `PantrixSelectStyle(minListWidth: …)`.
- **An option's `tagKey`** is the same in every language: `Select_country.SelectOption_tr`. Without one it is
  numbered.
- **A settings row** is `PantrixSwitchButton(checked:label:controlPosition: .end)`: the switch stands at the end of
  the row's width.
  Among rows that lead on to other screens it is a `PantrixListItem(_:checked:)`, which lines up with them and is turned
  by a press anywhere on it; `control: .checkbox` makes it one of several rows to be chosen.
- **`PantrixTriStateCheckbox`** is a "select all" over a list that is partly selected. Its `action` only asks: the app
  works out what the press leads to.
- **`readOnly: true`**, which the text and date fields, a checkbox, a switch and a radio button have, shows a value
  that is not to be changed and is still read; `.disabled(true)` is for a control that cannot be used now.

## Dates and times

- **The types.** `PantrixDate` is a day and `PantrixTime` a time on the wall; neither has a time zone. `Date` stays
  for moments ([platform.md](platform.md)).
- **Typed or chosen.** `PantrixDateTextField` takes digits in the language's order and opens a calendar;
  `PantrixDatePicker(selected:)` is the calendar alone, with `selectedRange:` for a stretch; `PantrixTimePicker` the
  columns alone; `PantrixElasticDatePicker` a range that moves with the clock, "the last 15 minutes".
- **Bounds.** `minDate`, `maxDate`, `isDateEnabled`; `minTime`, `maxTime`, `minuteStep`. The field itself says what is
  wrong with a day it does not take.
- **The value is nil until it is whole.** Half typed, or a day out of its bounds, leaves nil. A form's field is wrong
  then, also where it may stay empty and has no rule, but not while it is disabled. Outside a form, with `PantrixDateTextField(state:)`, ask
  `state.text.isEmpty || state.date != nil`.
- **`is24Hour`** is true in every language unless told: the field does not read the device's setting.
- **Today** for a bound comes from `PantrixToday { today in … }`, not from `PantrixDate.today()`: a test gives the
  clock.

## Files

`PantrixFileDrop(accept:multiple:maxSize:tagKey:onFiles:onRejected:)` opens the system's picker and takes what is
dropped. It keeps nothing: the app holds the `PantrixFile`s, lists them as `PantrixFileItem`s, and says itself why a
`PantrixRejectedFile` was refused (`reason`: `.type`, `.size`, `.count`).

## Code

`PantrixCodeEditor` works on a `PantrixCodeEditorState`, kept in `@State`, a line at a time.

```swift
struct ConfigEditor: View {
    @State private var code: PantrixCodeEditorState
    let keep: (String) -> Void

    init(text: String, keep: @escaping (String) -> Void) {
        _code = State(initialValue: PantrixCodeEditorState(text))
        self.keep = keep
    }

    var body: some View {
        PantrixCodeEditor(
            code,
            highlighter: IniHighlighter(),  // the app's own `PantrixCodeHighlighter`
            syntax: PantrixCodeSyntax(brackets: "[]", quotes: "\"", lineComment: "#"),
            tagKey: "config"
        )
        .frame(height: 320)
        // Not `text` at every key: it is put together when it is asked for.
        .task(id: code.revision) {
            guard code.revision > 0, (try? await Task.sleep(for: .milliseconds(500))) != nil else { return }
            keep(code.text)
        }
    }
}
```

- **Colours** come from the `highlighter`: from a line and the state the line before ended in, it gives the line's
  `PantrixCodeToken`s and the state it ends in. Without one the code has one colour.
- **`syntax`** names brackets, quotes and comments; `indent` is one step; `softWrap: true` breaks long lines.
- **Changes from the app** go through the state, each one step to undo: `replace(_:with:)`, `setText(_:)`,
  `edit { … }`. Places count UTF-16 units, lines count from nought.
- **Marks.** `lineMarks` by line and `rangeMarks` say what is wrong where. `revealLines(_:)` shows lines without
  moving the caret.
- **Find.** `⌘F` opens the bar on a keyboard; on a phone the app gives a button that calls `code.find.open()`.

## Mistakes

- **A rule that reads another field.** A rule's closure is `@Sendable`, and a field belongs to the main actor: hand it
  the value, `.satisfies(message) { [first = password.value] in $0 == first }`, not the field. In a `body` the
  compiler only warns.
- **A field that is hidden is still checked.** The form holds every field that was asked for, on the screen or not,
  until `reset()`. A hidden field in error stops the submit with nothing to be seen. Ask for the field all the same,
  with a rule that passes while it is hidden: `.satisfies(message) { [isCompany] in !isCompany || !$0.isEmpty }`.
- **Fields in a `LazyVStack`, a `List` or SwiftUI's `Form`.** A row that is not made has no place to go to, and
  `focusFirstError()` passes it over. A form is a `VStack` in a page that scrolls.
- **Work after `form.submit`.** It returns also where the form was not right. What depends on the sending goes into
  the closure.
- **One id, two values.** `form.field("size", "")` and `form.field("size", 0)` stop the app: an id has one type.
- **A `tagKey` beside a `field`.** Bound components have no such parameter.
- **A password in `@AppStorage` or `@SceneStorage`.** Both are written to the disk. Keep it in `@State` or in the
  form.
