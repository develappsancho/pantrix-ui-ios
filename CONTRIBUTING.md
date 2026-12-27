# Contributing to Pantrix UI iOS

Türkçesi: [CONTRIBUTING.tr.md](./CONTRIBUTING.tr.md)

This file says how a change comes into Pantrix UI iOS, what it carries and how it is checked. Its rules are the project's
own, and every change follows them, whoever writes it.

## Before you start

- A bug or an idea starts as an issue: what you saw or want, on which iOS versions and devices, and how to see it.
- A larger change starts as a design proposal in its issue, before any code: a new component, a new module or a change
  to public API. The proposal says what the change is for, a sketch of its API and where it lives, the options weighed,
  and the questions still open. Code follows once the proposal is agreed.
- A vulnerability is never reported in an issue: [SECURITY.md](./SECURITY.md) says how to report one.
- Everyone taking part follows the [code of conduct](./CODE_OF_CONDUCT.md).

## Setting up

- Xcode 27.3 or newer, with an iPhone 18 Pro Max simulator. The library runs on iOS 18 and newer.
- `./pantrix help` lists the repository's commands. The first one builds the tools, which takes a minute or two.
- The tests run in an app, `PantrixTestHost`, on the simulator: without an app there is no accessibility tree to find
  anything in. That is why they are in `Demo/PantrixDemo.xcodeproj` and not in the package.

## The library's measure

- **Written by hand.** Pantrix UI's Compose Multiplatform library is the measure of this one: its public API, its
  documentation, its tests, its screenshots, its tokens, its words and its tags. Its files are never converted by a tool.
- **Nothing of it is a dependency.** What this project needs, it writes.
- **What is compared is kept here.** That library's repository is not public, so `Parity/` holds what was read out of it at
  the commit that is followed: `api.json`, `tokens.json` and `words.json`. Nobody edits the three by hand;
  `./pantrix parity follow` writes them.
- **Its changes come in at the end of a stage.** The pin moves on purpose then, and what it changes is work of that stage.

## How the API reads

A parameter keeps its name and its place. Where SwiftUI has a way of its own that works on every view, that way is used.
`Parity/mapping.txt` holds the whole table; [the design](./docs/SWIFTUI_LIBRARY.md) has five components in both languages.

- **A type has the `Pantrix` prefix.** SwiftUI has a `ButtonStyle` and a `ToolbarItem` too.
- **A value and its callback are one binding:** `selected: $country`.
- **`tagKey` is the last parameter before the closures.** A new parameter goes right before it.
- **A slot is a `@ViewBuilder` closure** whose default is `{ EmptyView() }`. A slot that takes a value, such as a row's
  detail, gets a second initializer without it: Swift cannot tell the type of one that is left out.
- **Text is a `String`.** An app gives `String(localized:)`.

## The library's rules

- **Apple's frameworks alone.** No package and no UI library of another maker; Swift Charts neither, since the library draws
  its own charts. UIKit comes in only where SwiftUI has nothing.
- **Text goes through Pantrix's own wrappers,** not SwiftUI's `Text`, `TextField`, `SecureField` or `TextEditor`.
- **`PantrixStrings` holds words only.** A setting is a component's parameter. A new field has its words in English,
  Turkish and Arabic.
- **Automation tags are `Component_key`,** from `tagKey`, qualified by the test scope. Visible text is never the source of a
  tag.
- **The documentation says in full sentences what something is for,** not how it is drawn, and describes each parameter.
- **Sizes and colours come from tokens and styles.** A component's sizes live in its `…Style.swift` or in a named constant
  of its own geometry; its colours come from the theme or from its own colours.
- **An API newer than iOS 18** stands behind `#available`, with what older systems get in its place.
- **Nothing private.** What Apple has not made public never goes into `PantrixFoundation` or `PantrixComponents`: an app is
  turned down for it.

The lint holds these rules, each by its name (`./pantrix lint`). A finding is fixed, or let off where it stands, with its
reason:

```swift
.multilineTextAlignment(.left) // lint:allow FixedSide: A JSON document is laid out from the left in every language.
```

There is no baseline: an allowance without a reason, or one that allows nothing, is a finding too.

## Compatibility

From 1.0.0 on the library keeps to [Semantic Versioning](https://semver.org/spec/v2.0.0.html), and this is what it promises an
app within 1.x:

- **Source.** An app that compiles with one version compiles with every later one as it is. A name, a parameter, a type or a
  default that a call relies on goes only in 2.0.0. What is to go is deprecated first, with what takes its place.
- **Two things an app sees to.** An `enum` of the library may get another case in a minor version, so a `switch` over one has a
  `default`. A name the app gives an extension of its own does not start with `Pantrix` or `pantrix`.
- **Automation tags** keep their form, since an app's tests find components by them.
- **Looks and words** may be refined in a minor version, and the changelog says so.

The package is built from source with the app, so there is no compiled form to promise. `./pantrix release prepare` holds the
source promise: it reads the dumps in `API/` against the last release's, and refuses a version within 1.x that breaks a call.
It sees a name and its arguments; a type that changed under the same name is seen in the change of the dump itself.

## A new component

It comes in the same change with:

- its documentation, and its `#Preview`s in the light theme and the dark one, in a `…Previews.swift` beside it;
- its tests: found by its tag, read and acted on in a `HostedView`, and what it draws looked at in an `Ink`. What a gesture or a key works out is reckoned in a
  plain type of its own and tested there, since no test can send a touch from inside an app. What only a real press shows
  gets a scene in `Demo/PantrixStage` and a test in `UITests`, which stand outside of it;
- where it takes a `tagKey`, its name in `UntaggedControl`'s lists (`Tools/`), or among those that are only read;
- its scene in `Tests/Screenshots`, by the name and with the words of the Compose Multiplatform library's, and its two
  pictures in `Screenshots/`, light and dark: `./pantrix screenshots --record`. Look at them: a recording succeeds whatever
  it shows. Where a checkout of that library stands beside this one they are laid over its pictures of iOS too;
- a page in the demo, with its Maestro flow;
- its line in `ai/keywords.txt`: the words it is also known by, in English and in Turkish.

What the documentation of a public declaration says is read in Turkish too, in the demo's API tab and in the documents for
coding assistants: a comment that changes has its Turkish changed with it, in `Demo/PantrixDemo/tr.lproj/api.<Page>.md`.
`swift test --package-path ai` names what is missing.

## Before you open a pull request

- **Everything:** `./pantrix check`. Say in the pull request what was verified, on which devices, and what was not.
- **Public API:** when a public declaration changed on purpose, `./pantrix api --update`, with the rewritten `API/` in the
  same change. It names the calls that would no longer compile. A change that was not meant is a finding, not a dump to
  update.
- **Parity:** a difference that is meant gets a line in `Parity/known-differences.txt` with its reason. A Kotlin package
  that is written in full gets its line in `Parity/complete.txt`. `build/parity.txt` lists what is still to be written.
- **The tools:** `swift test --package-path Tools` when something in `Tools/` changed.
- **What a finger, a pointer, a key or VoiceOver does:** `./pantrix uitest`, on an iPad for the pointer, when a change
  touches it. It is not part of `check`.
- **On a simulator or a device:** a change that is seen or touched is tried by hand.

## A public repository

Anyone can read every commit that was ever made here. No path of a machine, no personal address, no signing team and no key
goes into a file, not even for one commit; `./pantrix check` looks for them. An app that takes the package downloads the
whole history with it, so pictures are recorded again only when they changed.

## Open items

- What catches the eye during a change and lies outside it, a bug, a risk, an inconsistency, something that could not
  be checked, goes into [docs/OPEN_ITEMS.md](./docs/OPEN_ITEMS.md) under its heading: where it is, what it is, and the
  fix proposed. The pull request names it.
- A small thing inside the change is fixed in it instead.
- A closed item is ticked and dated, with what closed it, and is never deleted.
- What is missing or wrong in the Compose Multiplatform library, the measure of this one, goes into
  [docs/PANTRIX_FINDINGS.md](./docs/PANTRIX_FINDINGS.md) instead.

## The changelog

[CHANGELOG.md](./CHANGELOG.md), and its Turkish copy [CHANGELOG.tr.md](./CHANGELOG.tr.md), say what changed for someone
who uses the library.

- **What gets a line:** a change a user of the library can see gets a line under `Unreleased`, in the same commit: a new
  or changed public API, a change in behaviour or look, a fix a user would notice. Tools, tests, the demo and
  documentation alone get none.
- **Where:** the line goes in the section of its kind: `Added`, `Changed`, `Deprecated`, `Removed`, `Fixed` or
  `Security`.
- **How:** it names the public API it is about and says, in one sentence, what changed for the user. A change that breaks
  a call or a behaviour starts with **Breaking:**.
- **Both files:** the same line goes in the Turkish copy, in its section.

## Commits

A commit message is one line, `[TYPE][Summary]`, and nothing else: no body and no trailers.

| Type | For |
| :--- | :--- |
| `DEV` | New or changed behaviour: features, API, refactors, tools, the demo |
| `FIX` | Behaviour that was wrong and is now right |
| `TEST` | Only tests, and the setup they run on |
| `DOCS` | Only documentation |
| `CI` | Only what the CI service runs |
| `RELEASE` | Preparing or marking a release |

- A commit that mixes takes the type of its main purpose; work handed over at once is one commit with one message.
- The summary is English, imperative, and starts with a capitalised verb; it names components and APIs by their public
  names; several changes are listed in it, each with its own verb, with commas and `and` before the last. It has no full
  stop.

## Releasing

A release is a tag of this repository, `1.0.0`: Swift's package manager takes the package by it, and there is nothing to
upload. The maintainer makes it, and nothing in the tools commits, tags or pushes. [The guide to it](./docs/RELEASING.md), in
Turkish, goes through each step, how a version is tried in an app before it is out, and what to do where a step fails.

1. `./pantrix release prepare 1.1.0` writes the version into the changelogs, the readmes, the skill and the demo. It refuses one
   that does not come after the last, that breaks a call within its major version, or that adds something in a patch. A small
   addition, which the maintainer wants out with the fixes, comes in one with `--with-additions`.
2. `./pantrix check`, and what it leaves out: `./pantrix uitest`, `./pantrix maestro` and `./pantrix speed`. Then the commit,
   `[RELEASE][Prepare 1.1.0]`, goes to `main`.
3. `./pantrix release try 1.1.0 --revision <commit>` makes an app with nothing of its own that takes the package from GitHub, and
   opens it.
4. The commit is tagged and the tag pushed. A tag never moves afterwards: the lock files of apps hold it.
5. `./pantrix release documents 1.1.0` writes the documents for coding assistants out of the tag into one file, which the
   site reads: `pantrix-ui-ios-documents-1.1.0.zip`.
6. `./pantrix release notes 1.1.0` writes the notes out of the changelog, and gives the command that publishes them with that
   file.

## Languages

- **Code, its documentation and commit messages** are in English.
- **The files at the root** (this one, the README, the changelog, the security policy and the code of conduct) are in
  English, each with a Turkish copy beside it (`*.tr.md`), and the two are changed together.
- **The guides** in `docs/guides` are in English and in Turkish, `x.md` and `x.tr.md`, of the same shape: the same headings,
  tables, lists and code. `./pantrix docs` reads the two against one another, and the library's names in both against the
  library.
- **What coding assistants read,** in `ai/`, is in English. What is written from the sources is written in Turkish too.
- **The design, the open items and the guide to a release** in `docs/` are in Turkish.

## Licence

Pantrix UI iOS is licensed under the [Apache License 2.0](./LICENSE). A contribution is made under the same licence: there is
no separate agreement to sign and no sign-off line in commits.
