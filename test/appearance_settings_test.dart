// MailGyver - a fork of Manymail.
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mailgyver/data/db/database.dart';
import 'package:mailgyver/data/models/app_settings.dart';
import 'package:mailgyver/data/repositories/settings_repository.dart';
import 'package:mailgyver/features/settings/whats_new_screen.dart';
import 'package:mailgyver/kit/kit_colors.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('theme, accent and language are kept', () async {
    final db = MailGyverDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = SettingsRepository(db);

    final fresh = await repository.get();
    expect(fresh.theme, ThemeChoice.system);
    expect(fresh.accent, Accent.system);
    expect(fresh.language, AppLanguage.system);

    await repository.update(
      (s) => s.copyWith(
        theme: ThemeChoice.dark,
        accent: Accent.copper,
        language: AppLanguage.french,
      ),
    );
    final saved = await repository.get();
    expect(saved.theme, ThemeChoice.dark);
    expect(saved.accent, Accent.copper);
    expect(saved.language, AppLanguage.french);
    expect(saved.language.locale?.languageCode, 'fr');
  });

  test('an app updated from version 0.2 keeps its settings', () async {
    // The settings table as schema 1 created it, with a signature in it.
    final db = MailGyverDatabase.forTesting(
      NativeDatabase.memory(
        setup: (raw) {
          raw
            ..execute('''
              CREATE TABLE app_settings (
                id INTEGER NOT NULL DEFAULT 1 PRIMARY KEY,
                default_domain_id INTEGER NULL,
                default_preset_id INTEGER NULL,
                biometric_lock_enabled INTEGER NOT NULL DEFAULT 0,
                attachment_warn_bytes INTEGER NOT NULL DEFAULT 20971520,
                sent_log_retention_days INTEGER NOT NULL DEFAULT 0,
                compose_html_by_default INTEGER NOT NULL DEFAULT 1,
                keep_sent_attachments INTEGER NOT NULL DEFAULT 0,
                default_signature TEXT NULL
              )''')
            ..execute(
              'INSERT INTO app_settings (id, default_signature) '
              "VALUES (1, '— Camille')",
            )
            ..execute('PRAGMA user_version = 1');
        },
      ),
    );
    addTearDown(db.close);

    final settings = await SettingsRepository(db).get();
    expect(settings.defaultSignature, '— Camille');
    expect(settings.theme, ThemeChoice.system);
    expect(settings.accent, Accent.system);
    expect(settings.contactSuggestions, ContactSuggestions.ask);
  });

  test('the answer about contacts is kept', () async {
    final db = MailGyverDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = SettingsRepository(db);

    expect((await repository.get()).contactSuggestions, ContactSuggestions.ask);
    await repository.update(
      (s) => s.copyWith(contactSuggestions: ContactSuggestions.off),
    );
    expect((await repository.get()).contactSuggestions, ContactSuggestions.off);
  });

  group('what\'s new', () {
    const source = '''
# Journal des changements · Changelog

## 0.3 — janvier 2027

### Français

Nouveau look.

- **Thème** : clair ou sombre.

### English

New look.

- **Theme**: light or dark.

## 0.1 — décembre 2026

- First version.
''';

    test('shows each release in the chosen language', () {
      final fr = parseChangelog(source, french: true);
      expect(fr.map((r) => r.title), ['0.3 — janvier 2027', '0.1 — décembre 2026']);
      expect(fr.first.lines.first.text, 'Nouveau look.');
      expect(fr.first.lines.last.bullet, isTrue);
      expect(fr.first.lines.last.text, '**Thème** : clair ou sombre.');

      final en = parseChangelog(source, french: false);
      expect(en.first.lines.first.text, 'New look.');
      // A release written once is shown as it is.
      expect(en.last.lines.single.text, 'First version.');
      expect(fr.last.lines.single.text, 'First version.');
    });

    test('reads the real changelog', () {
      final real = File('CHANGELOG.md').readAsStringSync();
      final releases = parseChangelog(real, french: true);
      expect(releases, isNotEmpty);
      expect(releases.every((r) => r.lines.isNotEmpty), isTrue);
    });
  });
}
