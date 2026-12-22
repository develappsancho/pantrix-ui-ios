# Security Policy

Türkçesi: [SECURITY.tr.md](./SECURITY.tr.md)

## Supported versions

Pantrix UI iOS has not had a release yet. Until the first one, 1.0.0, the main branch gets security fixes; after it, the
latest release does.

## Reporting a vulnerability

Do not report a vulnerability in an issue, a pull request or a discussion: everyone can read those. Report it through
GitHub's private vulnerability reporting: the repository's **Security** tab, then **Report a vulnerability**. Where that is
not open yet, write to the maintainer, [@developersancho](https://github.com/developersancho), and say only that there is
something to report.

A report says:

- the version or commit, the iOS versions and the devices it shows on;
- what an attacker can do, and what it takes;
- the steps that show it, with a proof of concept if there is one.

## What happens next

- **Within 5 working days:** an answer that the report arrived.
- **Within 30 days:** an assessment and a plan. They say whether it is a vulnerability, how severe it is, and when a fix
  can come.
- **The fix:** it comes in a release. The vulnerability is then described in the changelog's `Security` section and in a
  GitHub security advisory.
- **Credit:** the reporter is named for the find, if they wish.

Please keep the vulnerability to yourself until the fix is out.

## What is in scope

The library's own code, and above all what it promises:

- **Analytics carry no text.** An interaction is described by identity, never by content: text a person typed or read
  never goes into an event. A component that puts it there is a vulnerability, not a bug.
- **Files.** What the file API reads from the system's pickers and from drops.
- **The clipboard.** What the clipboard API copies, and when.
- **Input the app does not control.** A component that reads such input must not crash or hang on it.
- **What is published.** The package at this repository's version tags, and that a tag never moves.

## What is not in scope

- **The demo,** unless what it shows comes from the library.
- **The tools** in `Tools/`, which no app takes.
- **A vulnerability in one of Apple's frameworks.** Report it to Apple. When Pantrix UI iOS exposes it, it is in scope
  here.
