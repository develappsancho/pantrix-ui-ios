# Coding assistants

Türkçesi: [ai.tr.md](./ai.tr.md)

This guide is about the documents that teach a coding assistant (Claude, Copilot, Cursor and the like) this library:
what they are, how they are written, and how an assistant is given them. They are written out of the library's own
sources, so they say what is true of the version your app takes.

## 1. The problem

An assistant that has not read the library guesses:

- **It falls back on SwiftUI's own views.** It writes `Button` and `TextField`, which know nothing of the theme and have
  no automation tag.
- **It makes parameters up.** It writes `label:` where the parameter has no label, or gives two of them in the wrong
  order. Swift then refuses the call, and the assistant tries the next guess.
- **It mixes the libraries up.** Pantrix UI's Compose Multiplatform library has the same names. An assistant that knows
  it writes `onClick` and `modifier` in Swift.
- **It does not know the rules.** That a tag comes from `tagKey`, that a size comes from the theme, that a screen lays
  itself out by the window: no compiler says it.

A text written by hand helps with some of that, until a parameter is renamed. These documents are written again from the
sources each time, and a test stops the build where one of them says something that is not so.

## 2. What is written

| File | What it is | What it is for |
| :--- | :--- | :--- |
| `llms.txt` | The index, in the format of [llmstxt.org](https://llmstxt.org): the modules, the smallest app, the rules, and a line for each page, guide and module | What an assistant reads first |
| `pages/<key>.md` | A page of the demo: what the component is for, its features, its examples with their imports, its API | The one component a screen needs |
| `api/<module>.md` | The whole public API of a module | Looking a declaration up |
| `guides/<key>.md` | A guide such as this one: how one part of an app is done | Dates, files, tests, windows |
| `llms-full.txt` | All of it in one file, without links | An index of documents, or a model that reads it whole |
| `pantrix-ui-ios.json` | The library as data: pages, examples, components, declarations, parameters | Tools and sites |
| `pantrix-ui-ios.schema.json` | The JSON Schema of that file | A tool that reads it |
| `skills/pantrix-ui-ios/` | The skill: the rules, SwiftUI's names beside Pantrix's, the steps of writing and of reviewing a screen, and a reference for each part of the library | An assistant that takes skills |
| `CHANGELOG.md` | What changed in each version | Moving to a new version |
| `tr/…` | The pages, the API, the guides, the data and the changelog in Turkish | Reading them in Turkish |
| `files.txt` | The path of every file | A program that copies them |

## 3. Writing them

The package in the `ai` folder writes them. It depends on nothing but Foundation, so it builds in seconds, and it reads
the sources it stands beside: the checkout your app already has.

For an app that is a Swift package:

```bash
swift run --package-path .build/checkouts/pantrix-ui-ios/ai pantrix-documents write build/pantrix
```

For an app in Xcode, the checkout is under `SourcePackages/checkouts/` in the project's derived data. Xcode shows it:
open a file of the package, then **File → Show in Finder**.

In the library's own repository one command writes them into `ai/generated`, which git ignores:

```bash
./pantrix ai
```

A site that serves the documents gives its address, and the links in `llms.txt` are then whole:

```bash
swift run --package-path ai pantrix-documents write public --address https://example.com/pantrix-ui-ios
```

Writing them again replaces what changed and takes away what is no longer written. Other files in the folder are left
alone.

## 4. Giving them to an assistant

### The skill

The skill is the shortest way: a folder an assistant reads when the work calls for it. The command writes it into the
folder your assistant reads its skills from. For Claude Code that is `.claude/skills` in the project, or
`~/.claude/skills` for all of your projects:

```bash
swift run --package-path .build/checkouts/pantrix-ui-ios/ai pantrix-documents skill .claude/skills
```

Put the folder into git, and everyone who works on the app has it. Write it again when the app moves to a new version of
the library.

### The documents

An assistant that takes no skills is told where the documents are, in the file it reads at the start (`AGENTS.md`,
`CLAUDE.md`, or its own settings):

```text
This app is written with Pantrix UI iOS. Its documents are in build/pantrix: read llms.txt first,
then pages/<key>.md of each component before you call it.
```

Give an assistant with little room one page, `pages/date-picker.md`, instead of everything.

## 5. What the assistant still has to do

- **Build.** The documents name every parameter, and the compiler has the last word. Ask the assistant to build after
  each screen.
- **Run the lint.** `pantrix-lint` finds a control without a `tagKey`, an image that says nothing of itself and a fixed
  side: the [lint guide](./lint.md) says how.
- **Test.** The [testing guide](./testing.md) has the test theme and the tags.

## 6. Where each text comes from

| What the documents say | Where it is written |
| :--- | :--- |
| What a declaration does, and each parameter | The documentation comment over it, in `Sources` |
| The Turkish of that | `Demo/PantrixDemo/tr.lproj/api.<Page>.md` |
| A page's summary, its features and its examples | The page's file in `Demo/PantrixDemo/Samples`, whose examples the demo compiles and draws |
| The words a component is also known by | `ai/keywords.txt` |
| The rules, and the references of the skill | `ai/skills/pantrix-ui-ios` |
| The guides | `docs/guides` |

So a mistake in a document is put right where it is written, not in the document.

## 7. What holds them

- **Every public name is there**, with its documentation, its file and its Turkish: `DocumentsTests` and
  `ApiTurkishTests`, in `ai/Tests`. A component without its line in `ai/keywords.txt` stops the writing.
- **The data is as its schema says,** and every link of `llms.txt` leads to a document.
- **The skill and the guides are read against the library** by `./pantrix docs`: every name that starts with `Pantrix`,
  every member and every argument of a call in their code has to be the library's, in its order. The two languages of a
  guide have the same headings, tables, lists and code.
- **The examples compile,** for they are the demo's own.
