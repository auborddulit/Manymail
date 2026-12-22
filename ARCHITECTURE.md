# MailGyver architecture and internals

The detail behind [`README.md`](README.md). Read that first for what the app
is; this is for changing it.

---

## Architecture

Four layers, one direction of dependency: **UI → repositories → (drift |
secure storage | SMTP)**. Riverpod providers are the only wiring; no widget
touches the database or a socket directly.

```
lib/
  core/
    address_suggestions.dart     matching addresses while typing "To"
    html_import.dart             reading an HTML newsletter file
    transcript.dart              SMTP transcript capture + credential redaction
    validation/rfc5322.dart      local-part validation, address parsing
    header_policy.dart           which custom headers are allowed
    rich_text/body_converter.dart  Delta -> HTML and Delta -> plain text
  data/
    db/database.dart             drift database, migrations, WAL
    db/tables.dart               schema
    models/                      plain Dart models, drift-free
    repositories/                domain + preset CRUD, pairs rows with secrets
    secure/credential_store.dart the only place passwords are read or written
    share_intake.dart            files shared or opened with the app
    phone_contacts.dart          contact picker and optional contact search
  smtp/
    smtp_transport.dart          the SMTP protocol itself
    smtp_session.dart            connect → EHLO → STARTTLS → AUTH
    send_service.dart            MAIL FROM → RCPT TO → DATA, every reply checked
    message_composer.dart        our model → MIME (via enough_mail)
    smtp_failure.dart            transient / permanent classification
    connection_tester.dart       per-step connection report
    smtp_config.dart             resolved connection settings
  background/
    retry_policy.dart            exponential backoff, attempt limit
    outbox_worker.dart           WorkManager entry point, runs due messages
    outbox_scheduler.dart        books the next wake-up
  data/outbox_transition.dart    pure rules: sent / queued / failed
  features/compose/              the composer, its card, the sending sheet
  features/drafts/ outbox/ sent/ the three message lists
  features/domains/              domains and identities; "Save and test" sheet
  features/settings/             settings, About, What's new, backup
  features/lock/                 the optional app lock
  features/shell/                header and bottom navigation
  kit/                           the auborddulit kit: colours, theme, widgets, icon
  l10n/                          app_en.arb, app_fr.arb and the generated code;
                                 labels.dart, failure_text.dart
  routing/, providers.dart, app.dart, main.dart
android/app/src/main/kotlin/…    MainActivity.kt, SharedFiles.kt, Contacts.kt
tool/fake_smtp_server.dart       scriptable SMTP server for tests
```

### Why MailGyver speaks SMTP directly

The app uses `enough_mail` to **build MIME messages** — that part is excellent —
but not to send them. Its `SmtpClient` has a defect that is disqualifying for
this particular app:

```dart
// enough_mail 2.1.7, smtp_sendmail_command.dart
case _SmtpSendCommandSequence.mailFrom:
  _currentStep = _SmtpSendCommandSequence.rcptTo;
  _recipientIndex++;
  return _getRecipientToCommand(recipientEmails[0]);   // never checks the reply
```

After `MAIL FROM`, it advances to `RCPT TO` **without inspecting the response**.
A `550 5.7.1 Sender address rejected: not owned by user` is therefore ignored,
the conversation continues, and `sendMessage` reports **success** for a message
the server refused.

Surfacing exactly that rejection is this app's core promise, so
`lib/smtp/smtp_transport.dart` implements SMTP directly (~400 lines) and checks
every reply. This is verified by
`test/smtp_integration_test.dart` → *"a 5xx on MAIL FROM is reported, never
swallowed"*.

A second, smaller reason: `enough_mail`'s EHLO only completes when the whole
multi-line reply arrives in a single read, so a server whose reply is split
across TCP segments hangs the client. The transport here assembles replies by
the RFC 5321 continuation rule (`250-` vs `250 `) instead.

---

## Security model

**Passwords never touch the database.** A `Domains` row stores only
`credentialKeyId`, an opaque UUID. The password lives in
`flutter_secure_storage`, which on Android v11 encrypts values with AES-GCM
under a key wrapped by the Android Keystore (RSA-OAEP, API 23+).

**Redaction happens at one chokepoint.** `SmtpTranscript.add()` redacts
credentials *as it records*, not at the UI layer:

- `AUTH PLAIN <base64>` → the mechanism is kept, the payload is replaced
- every client line during an AUTH exchange (LOGIN's two base64 steps,
  CRAM-MD5's digest) is replaced
- any registered secret is scrubbed wherever it appears, as a second defence

A credential therefore cannot reach the transcript, the database, an error
message or a log without passing through that one method. Covered by
`test/transcript_test.dart` and asserted end-to-end in
*"never leaks the password into the transcript"*.

**CRAM-MD5 is preferred on unencrypted connections** so the password stays off
the wire. If only PLAIN/LOGIN are offered without TLS, the app says so plainly
rather than quietly sending them.

**No analytics, no telemetry, no crash reporting.** The app makes no network
connection other than to the SMTP servers you configure. Android permissions
are limited to these, granted at install time:

| Permission | Why |
|---|---|
| `INTERNET` | connecting to your SMTP servers, and nothing else |
| `ACCESS_NETWORK_STATE` | holds a retry back until there is a network, instead of waking to fail |
| `WAKE_LOCK` | lets WorkManager finish an outbox retry without the device sleeping mid-send |
| `RECEIVE_BOOT_COMPLETED` | restores pending retries after a reboot, so a queued message is not stranded |
| `USE_BIOMETRIC`, `USE_FINGERPRINT` | the optional app lock, only used once you turn it on. `USE_FINGERPRINT` is the pre-API-29 equivalent, added by `local_auth` |
| `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` | generated by AndroidX itself. Signature-level, holdable only by this app, grants access to nothing |

and one asked for only if the user agrees:

| Permission | Why |
|---|---|
| `READ_CONTACTS` | suggestions from the contacts while typing an address. Asked from the one-time card in the composer, or from Settings › Sending. Nothing read leaves the phone |

That is the **complete** merged list, plugins included — verify it yourself with:

    grep -o 'android:name="android.permission[^"]*"'       build/app/intermediates/merged_manifests/release/processReleaseManifest/AndroidManifest.xml | sort -u

The **only** runtime permission prompt is the contacts one, and only after the
user taps "Allow". The 👤 button needs no permission: it opens Android's own
contact picker (`ACTION_PICK` on emails), which lends the app the one address
tapped.

Three permissions that `androidx.work` declares by default are explicitly
removed in `android/app/src/main/AndroidManifest.xml` with `tools:node="remove"`:
`FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_SHORT_SERVICE` and
`POST_NOTIFICATIONS`. The outbox schedules ordinary deferred work — it never
calls `setForegroundAsync`, never asks for expedited quota and never posts a
notification. Keeping them would also oblige the Play listing to justify a
foreground service that does not exist.

The app also registers share-sheet intent filters (`SEND`, `SEND_MULTIPLE`) so
other apps can share text and files into a new message, and a `VIEW` filter for
`text/html` so an HTML file can be opened with the app as a newsletter. Intent
filters need no permission.

Shares are read by the app's own Android code (`MainActivity.kt`,
`SharedFiles.kt`), not a plugin. Every shared `content://` link is copied into
the cache through `ContentResolver`, under its display name, on a background
thread. Guessing a file path from the link, as share plugins do, fails for
document providers such as Nextcloud, SD cards and cloud drives. The copies are
then **copied** into app storage, because Android is free to clear the cache;
copies older than a day are cleared from the cache at the next share.

Contacts go through `Contacts.kt` on the `mailgyver/contacts` channel:
`pick` (no permission), `allowed`, `allow` (the runtime prompt) and `search`,
which queries `Email.CONTENT_FILTER_URI` and returns nothing unless the
permission is granted. The composer only calls `search` once the user has
turned the suggestions on.

---

## Look and languages

The look follows the owner's kit (*kit identité*), reimplemented as a Flutter
theme in `lib/kit/`: `kit_colors.dart` holds the kit's colours and the
`KitColors` theme extension, `kit_theme.dart` maps them onto Material, and
`kit_widgets.dart` has the header, the card rows and the section titles.
With the "System" accent the phone's own colours are used through
`dynamic_color` when Android offers them; otherwise one of the six kit accents.

No visible text is written in Dart. Every string is a key in
`lib/l10n/app_en.arb` (English, the template) and `app_fr.arb` (French,
*tutoiement*), both with the same keys. `labels.dart` names enums in the
user's language; `failure_text.dart` turns an `SmtpFailure` into a title and
advice. `SmtpFailure.summary` and `lastError` stay in English for logs and the
technical details only.

---

## How a send is shown

`SendService.send` reports `SendStep`s (connecting, identifying, sending,
awaiting the reply) through a callback, and the sending sheet
(`send_result_sheet.dart`) shows them live. The outcome then ends one of three
ways (`SendEnding`): **sent**; **waiting**, for a retryable failure, the mail
staying queued in "To send"; or **refused**, with the server's reply verbatim
and advice from `failure_text.dart`.

A failure that the app finds itself, rather than the server, carries a
`SendProblem` (no recipient, unsafe address, connection lost after the data,
already sending, domain deleted, send interrupted), so it gets its own
explanation. The stored message keeps `failureCode` (`kind|stage|problem`), so
"To send" can explain an old failure in the current language.

Suggestions under "To" come from `MessageRepository.watchUsedAddresses`, which
reads only the recipient columns of sent messages, then from the contacts
when allowed.

### Database versions

| Version | Change |
|---|---|
| 1 | first schema |
| 2 | theme, accent and language in the settings |
| 3 | whether to suggest contacts |
| 4 | `failureCode` on messages |

Each step is an `addColumn` in `database.dart`;
`test/appearance_settings_test.dart` opens a version 1 database and checks it
upgrades.

---

## How a message is assembled

The MIME tree matches what the message actually holds, and nothing more — a
needlessly nested message is one some clients render badly:

```
plain only                  text/plain
rich                        multipart/alternative
                             |- text/plain        (derived from the document)
                             '- text/html
rich + inline images        multipart/related
                             |- multipart/alternative
                             '- image/*           (Content-ID, inline)
any of the above + files    multipart/mixed
                             |- <the above>
                             '- application/*     (attachment)
```

Two details worth stating:

- **The plain-text alternative is derived from the editor's Delta, not by
  stripping tags from the HTML.** Going through the source document keeps list
  markers, quote markers and link targets that tag-stripping throws away — a
  link renders as `the docs <https://example.com/docs>` rather than a bare
  label pointing nowhere.
- **The plain-text toggle is not cosmetic.** In plain mode no `text/html` part
  is generated at all, even if a rich body was written earlier and is still
  stored on the draft.

`test/mime_structure_test.dart` asserts each shape above, including that Bcc
never reaches the headers whatever the structure.

---

## How the outbox decides to retry

There is one rule, in one place (`lib/data/outbox_transition.dart`), so the
composer, a manual retry and the background worker cannot disagree:

| Outcome | Status | Retried? |
|---|---|---|
| Accepted | `sent` | — |
| No network, timeout, dropped connection | `queued` | yes, with backoff |
| `4xx` — server busy or temporarily unable | `queued` | yes, with backoff |
| `5xx` — sender refused, bad credentials | `failed` | **no** |
| TLS handshake or certificate failure | `failed` | **no** |

A refusal is never retried, because asking the same server the same question
again cannot change the answer — it would only hide the real problem behind a
spinner. Backoff is 30s, 1m, 2m, 4m … capped at 6 hours, with ±20% jitter, for
up to 10 attempts; after that the message waits in the outbox for a manual
retry and says so.

The schedule has a single source of truth: each queued message stores its own
`nextRetryAt`, and WorkManager is asked to wake once at the earliest of those,
constrained to `NetworkType.connected`. WorkManager's own backoff applies only
if the *task* fails to run, never to individual messages.

**Caveat worth knowing:** OEM battery optimisation can delay or drop background
work arbitrarily, and Android will not run a force-stopped app's jobs at all
until it is opened again. The outbox therefore always offers a manual retry and
never depends solely on the scheduler.

---

## Configuration backup

**Encrypted export** carries everything, SMTP passwords included. The
passphrase is stretched with **Argon2id** (19 MiB, 2 iterations, 1 lane — the
OWASP floor) and the payload sealed with **AES-GCM-256**. The salt, nonce and
the KDF cost are written into the file, so a file exported today still opens
after those defaults are tuned. AES-GCM is authenticated, so an altered file
fails to open rather than yielding plausible rubbish.

```json
{
  "format": "manymail.config",
  "encrypted": true,
  "kdf":    { "algorithm": "argon2id", "memoryKiB": 19456, "salt": "..." },
  "cipher": { "algorithm": "aes-gcm-256", "nonce": "...", "ciphertext": "...", "mac": "..." }
}
```

**Unencrypted export never contains passwords.** There is no option to write
them in the clear. The file says so itself, in a `README` field, so finding it
later does not leave you wondering why importing it cannot connect.

**Where exports land.** Both go through Android's system save sheet, opened on
**Downloads** with the file name filled in, via
`FilePicker.saveFile(initialDirectory: …)` and `EXTRA_INITIAL_URI`. They used
to be written to the app's private documents directory, which nothing else on
the device can browse — a backup you could not retrieve.

Writing straight into `/Download` without the sheet was rejected deliberately:
it needs `WRITE_EXTERNAL_STORAGE` on API 28 and below, or a MediaStore insert
through a platform channel above it. MailGyver shows no runtime permission
prompts at all, and a backup file is not worth being the first one. The sheet
costs a single tap and tells the user exactly where the file went.

The save sheet returns only the document URI's *path*
(`/document/primary:Download/manymail-config-….json`), not a `content://`
URI, so the confirmation dialog strips everything up to the storage volume's
colon and shows `Download/manymail-config-….json`.

Import previews what it found before changing anything, and offers **merge** or
**replace**; replace deletes through the repository so stored passwords go with
their domains rather than being orphaned in the keystore.

`test/config_crypto_test.dart` covers the round trip, a wrong passphrase, a
tampered ciphertext, a foreign file, and that a fresh salt and nonce are used
every time.

---

## Testing

```bash
flutter test           # unit, widget and local integration tests
flutter analyze        # must be clean
```

`tool/fake_smtp_server.dart` is a scriptable SMTP server the integration tests
drive, so the interesting failure modes are deterministic and need no real mail
host. Run it by hand too:

```bash
dart run tool/fake_smtp_server.dart --port 2525                    # accepts everything
dart run tool/fake_smtp_server.dart --port 2526 --reject-sender    # 550 on MAIL FROM
dart run tool/fake_smtp_server.dart --port 2527 --transient        # 451 on MAIL FROM
dart run tool/fake_smtp_server.dart --port 2528 --reject-auth      # 535 on AUTH
```

Credentials are `user` / `password`, and it prints each accepted message with
its envelope and full MIME, which is the quickest way to see what the app
actually puts on the wire. From the Android emulator the host machine is
`10.0.2.2`, so configure a domain with host `10.0.2.2`, port `2525`, security
`None`.

What the suite covers:

| Area | File |
|---|---|
| Credential redaction in transcripts | `test/transcript_test.dart` |
| Local-part validation, address parsing | `test/rfc5322_test.dart` |
| SMTP handshake, auth mechanisms, sender rejection | `test/smtp_integration_test.dart` |
| Envelope, Bcc, custom headers, send outcomes | `test/send_path_test.dart` |
| MIME tree for every body/attachment combination | `test/mime_structure_test.dart` |
| Delta to HTML and plain text | `test/body_converter_test.dart` |
| Retry backoff and the attempt limit | `test/retry_policy_test.dart` |
| sent / queued / failed transitions | `test/outbox_transition_test.dart` |
| Export encryption, tampering, wrong passphrase | `test/config_crypto_test.dart` |
| Recipient chip entry | `test/recipient_field_test.dart` |
| Address suggestions, used-address history | `test/address_suggestions_test.dart` |
| The sending sheet, endings and explanations | `test/send_sheet_test.dart` |
| Empty tabs and their "Write a mail" button | `test/empty_states_test.dart` |
| Every screen at 200 % text, French and English, with no overflow | `test/large_text_test.dart` |
| Kit theme, From row, label column width | `test/kit_theme_test.dart`, `test/from_summary_test.dart` |
| Settings persistence, migrations, What's new | `test/appearance_settings_test.dart` |
| Claiming, interrupted sends | `test/outbox_claim_test.dart`, `test/send_safety_test.dart` |
| Shared files, HTML import, attachment clean-up | `test/share_intake_test.dart`, `test/html_import_test.dart`, `test/attachment_cleanup_test.dart` |
| Configuration import | `test/config_import_test.dart` |

---

## Build configuration notes

### SQLite is compiled from source

`package:sqlite3`'s build hook downloads a precompiled `libsqlite3.so` from
GitHub unless told otherwise. `pubspec.yaml` tells it otherwise:

```yaml
hooks:
  user_defines:
    sqlite3:
      source: source
      path: third_party/sqlite/sqlite3.c
```

The amalgamation in `third_party/sqlite/` is the exact SQLite release the
package would have downloaded (3.53.4 for `sqlite3` 3.5.2), so behaviour did
not change. After stripping, the library in the APK is byte-identical to the
one compiled from that file, and a database written by the old prebuilt library
opens unchanged.

F-Droid forbids prebuilt native binaries, which is why this exists. It applies
to every build so that Play and F-Droid ship the same SQLite.

The hook compiles for each Android ABI with the NDK, and for the host during
`flutter test`. `flutter build apk` does **not** compile for the host, so a
build server needs only the NDK.

### Release signing

`android/app/build.gradle.kts` looks for the release key in this order:

1. the `MAILGYVER_KEYSTORE`, `MAILGYVER_KEYSTORE_PASSWORD`,
   `MAILGYVER_KEY_ALIAS` and `MAILGYVER_KEY_PASSWORD` environment variables,
   which the GitHub Actions build sets from the repository's Secrets;
2. `android/key.properties`, for a local signed build.

With neither, the release APK is signed with the **debug** key, so a trial APK
still installs; it cannot replace an app signed with the real key.
`MAILGYVER_UNSIGNED=true` produces an unsigned APK instead, which is what an
F-Droid recipe needs.

If a keystore is named but does not exist, the build **fails** rather than
falling back. `storeFile` separators are normalised, because a `.properties`
file treats a backslash as an escape and silently mangles `D:\path\to\key.jks`.

### Versions and the GitHub Actions build

`.github/workflows/fabrication.yml` follows the rules of the shared build of
the owner's apps (kit-graphisme-app, style guide § 13), rewritten for Flutter:

- every pull request: analysis, tests, licence audit, and a trial APK
  (artifact `apk-essai`), built without the release key;
- every merge into `main`: a signed `MailGyver.apk` and its `.sha256`,
  published as release `vX.Y.N` and under the fixed tag `latest`.

`X.Y` is the start of `version:` in `pubspec.yaml`; `N` is the workflow run
number, passed as `--build-name=X.Y.N --build-number=N`. The app reads the same
string from `--dart-define=APP_VERSION`. One universal APK is built, so the
version code is simply `N`.

### No dependency-info block in APKs

`dependenciesInfo { includeInApk = false }`. By default AGP writes the
dependency list into each signed APK's signing block, encrypted to a key only
Google holds. F-Droid asks apps to turn it off, and it would break any
reproducible-build comparison. It stays on for the App Bundle, where Play
Console uses it to flag known-vulnerable SDKs.

### Other non-default settings

- `android/app/build.gradle.kts` does **not** set `ndkVersion`. Flutter's
  plugin supplies its own (`28.2.13676358` for Flutter 3.47.4), and setting it
  here makes Gradle try to auto-install the NDK through the deprecated
  `sdkmanager` shim, which crashes on current cmdline-tools. Install the NDK
  through Android Studio instead.
- `compileSdk` is 37 rather than 36. `receive_sharing_intent` needed it; that
  plugin has since been replaced by MailGyver's own share handling
  (`MainActivity.kt`, `SharedFiles.kt`), and 37 is kept because it changes
  nothing at runtime: `targetSdk` stays at 36.
- `compileSdkMinor = 0` accompanies it. Android 17 ships as the platform
  package `android-37.0`, but AGP turns a bare `compileSdk = 37` into the
  lookup hash `android-37`. That resolves when the platform was installed
  beforehand and fails when Gradle installs it mid-build — which is every
  fresh CI runner and F-Droid's build server — with *"Failed to find target
  with hash string 'android-37'"*. The minor level makes AGP ask for
  `android-37.0`. Verified by building against an SDK with API 37 absent:
  fails without it, passes with it.
- The same fix is applied to **plugin** modules from `android/build.gradle.kts`,
  for any plugin that sets a bare `compileSdk 37` in its own build file, which
  lives in the pub cache and cannot be edited (`receive_sharing_intent` did). A
  `finalizeDsl` callback adds the minor level to any library module asking for
  a bare 37, after its script runs and before AGP locks the DSL. Checked by
  printing every module's resolved `compileSdkVersion`: no module requests
  `android-37`.
- `android/gradle.properties` sets `kotlin.incremental=false` and
  `kotlin.compiler.execution.strategy=in-process`. Kotlin's incremental
  compiler leaves `.tab` cache files locked on Windows, failing the build with
  *"Could not close incremental caches"*.

If `adb` cannot see your device and `flutter doctor` warns about multiple `adb`
binaries, the SDK's copy and another one (Chocolatey's, say) are fighting.
Restart the server from the SDK's:

```bash
adb kill-server
"$ANDROID_HOME/platform-tools/adb" start-server
```

---
