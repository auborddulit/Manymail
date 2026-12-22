# Contributing to MailGyver

Thanks for looking. MailGyver is a small, deliberately narrow app and I would
rather keep it that way than grow it into a general mail client.

## The one rule that shapes everything

**MailGyver never prevents a send client-side.** If a server is going to reject
a From address it does not own, the app attempts the send as typed and shows
the server's actual reply, verbatim. Patches that add "helpful" client-side
validation which *blocks* a send will be declined. Warnings and hints are
welcome; gates are not.

Three related rules:

1. **Send-only.** No IMAP, no POP, no inbox, no sync. Ever.
2. **No telemetry.** No analytics, no crash reporting, no phone-home. The only
   network connections are to the SMTP servers the user configures. A patch
   that adds a network call anywhere else will be declined.
3. **Passwords never leave the Keystore.** They must not reach the SQLite
   database, a log, an error message, a transcript or an export. There is one
   redaction chokepoint, [`lib/core/transcript.dart`](lib/core/transcript.dart),
   and it should stay the only one.

## Licence of contributions

MailGyver is **GPL-3.0-or-later**. By opening a pull request you agree that your
contribution is licensed under those terms. There is no CLA and I do not ask
you to assign copyright — you keep yours.

New source files need the standard header:

    // MailGyver - a fork of MailGyver.
    // Copyright (C) 2026 Bunny Pranav
    // Copyright (C) 2026 auborddulit
    // SPDX-License-Identifier: GPL-3.0-or-later
    //
    // This file is part of MailGyver, distributed under the GNU General Public
    // License v3 or later. See the LICENSE file at the root of this repository.

If you are adding a substantial new file of your own, add yourself on a second
copyright line rather than replacing the existing one.

## Adding a dependency

MailGyver is GPL-3.0, so a new dependency must be under a GPL-compatible
licence. Run the audit before you open the PR:

    python tool/audit_licenses.py

It exits non-zero on anything incompatible. Please also say in the PR why the
dependency earns its place — the app ships a lot of functionality on a short
list of packages and that is intentional.

## Getting set up

You need the Flutter version in `.flutter-version`, the Android NDK
`28.2.13676358`, and a C compiler for your own machine (Visual Studio Build
Tools, Xcode command-line tools, or `clang`/`gcc`). SQLite is compiled from
`third_party/sqlite/` rather than downloaded, and `flutter test` compiles it for
the host.

    flutter pub get
    dart run build_runner build --delete-conflicting-outputs
    flutter test

`build_runner` generates the drift database code; nothing compiles without it.

Without a release key, `flutter build apk --release` signs with the debug key,
so the APK installs for testing. See ARCHITECTURE.md, "Release signing".

## Things that must stay true for F-Droid

MailGyver must stay buildable by F-Droid, from this repository alone:

- **No prebuilt native binaries, and no downloads at build time.** Leave the
  `hooks:` block in `pubspec.yaml` alone. A new dependency that downloads or
  bundles a `.so`, `.jar` or `.aar` needs discussing first.
- **No non-free dependencies.** No Google Play Services, Firebase, Play Core,
  ML Kit, or proprietary analytics or ad SDKs — even optional ones.

## Before you open a pull request

    flutter analyze            # must be clean
    flutter test               # must be green

Both are non-negotiable. No visible text in Dart: add the key to both
`lib/l10n/app_en.arb` and `app_fr.arb`, then run `flutter gen-l10n`. A schema
change gets a new version and an `addColumn` step in `database.dart`, and the
generated `database.g.dart` comes from

    dart run build_runner build --delete-conflicting-outputs

If you touch the SMTP layer, test against the local
fake server rather than a real one:

    dart tool/fake_smtp_server.dart --port 2525

It scripts the awkward cases on demand — `--reject-sender` for a 5xx sender
refusal, `--transient` for a 4xx, `--reject-auth`, `--no-auth`. The integration
tests drive it directly.

## Things I will probably say no to

- Receiving mail, in any form.
- Binding the From address to the SMTP username "for safety".
- Reading the address book without asking, or for anything but address
  suggestions. Contacts are read only after the user taps "Allow", and nothing
  read ever leaves the phone.
- Cloud sync or cloud backup of configuration.
- Anything that makes a password recoverable outside the Keystore.

## Things I would genuinely welcome

- iOS support. The code is already platform-clean; nobody has built or tested
  it there.
- More languages. Every visible string is in `lib/l10n/app_en.arb`; a new
  `app_xx.arb` with the same keys is all a translation needs.
- More SASL mechanisms, particularly XOAUTH2 for providers that require it.
- Real-world SMTP quirks: servers whose replies break the current parser, with
  a transcript attached.
- Accessibility fixes. Screen-reader labelling has had no dedicated pass.

## Reporting a bug

A redacted SMTP transcript is worth more than a description. The app produces
one for you, already stripped of credentials — Settings and the send-result
sheet both expose it. Please check it before posting anyway.

Security issues go to [`SECURITY.md`](SECURITY.md), not the public tracker.
