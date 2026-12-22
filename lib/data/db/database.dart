// MailGyver - a fork of Manymail.
// Copyright (C) 2026 Bunny Pranav
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

// The generated part file references these enums directly. A part sees only
// its parent library's own imports, not transitive ones, so importing the
// enums here is required even though `tables.dart` already does.
import '../models/enums.dart';
import 'tables.dart';

export '../models/enums.dart';
export 'tables.dart';

part 'database.g.dart';

/// MailGyver's local store.
///
/// Everything the app knows lives here — there is no server sync of any kind.
/// The one exception is SMTP passwords, which are held in
/// `flutter_secure_storage` and referenced from `Domains.credentialKeyId`.
///
/// WAL is enabled so the WorkManager outbox worker, which runs in its own
/// isolate with its own connection, can read while the UI writes.
@DriftDatabase(
  tables: [Domains, IdentityPresets, Messages, Attachments, AppSettingsTable],
)
class MailGyverDatabase extends _$MailGyverDatabase {
  MailGyverDatabase() : super(_openConnection());

  /// In-memory instance for tests.
  MailGyverDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _ensureSettingsRow();
    },
    onUpgrade: (m, from, to) async {
      // 2: theme, accent colour and language.
      if (from < 2) {
        await m.addColumn(appSettingsTable, appSettingsTable.themeChoice);
        await m.addColumn(appSettingsTable, appSettingsTable.accent);
        await m.addColumn(appSettingsTable, appSettingsTable.language);
      }
      // 3: suggestions from the phone's contacts.
      if (from < 3) {
        await m.addColumn(
          appSettingsTable,
          appSettingsTable.contactSuggestions,
        );
      }
      // 4: the kind of the last failure, to explain it in the user's language.
      if (from < 4) {
        await m.addColumn(messages, messages.failureCode);
      }
    },
    beforeOpen: (details) async {
      // Referential integrity is off by default in SQLite; the schema relies on
      // it for cascade deletes of presets and attachments.
      await customStatement('PRAGMA foreign_keys = ON');
      await customStatement('PRAGMA journal_mode = WAL');
      if (details.wasCreated) return;
      await _ensureSettingsRow();
    },
  );

  /// Guarantees the single settings row exists, so reads never have to cope
  /// with its absence.
  Future<void> _ensureSettingsRow() async {
    await into(appSettingsTable).insert(
      const AppSettingsTableCompanion(id: Value(1)),
      mode: InsertMode.insertOrIgnore,
    );
  }
}

QueryExecutor _openConnection() => driftDatabase(name: 'manymail');
