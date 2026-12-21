// MailGyver - a fork of Manymail.
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mailgyver/data/db/database.dart';
import 'package:mailgyver/data/models/outgoing_message.dart';
import 'package:mailgyver/data/repositories/attachment_repository.dart';
import 'package:mailgyver/data/repositories/message_repository.dart';
import 'package:path/path.dart' as p;

/// Attachment files must leave the phone together with their message.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late MailGyverDatabase db;
  late MessageRepository messages;
  late Directory store;

  setUp(() async {
    db = MailGyverDatabase.forTesting(NativeDatabase.memory());
    messages = MessageRepository(db);
    store = await Directory.systemTemp.createTemp('attachments');
  });
  tearDown(() async {
    await db.close();
    if (store.existsSync()) await store.delete(recursive: true);
  });

  Future<File> storedFile(String folder) async {
    final dir = await Directory(p.join(store.path, folder)).create();
    return File(p.join(dir.path, 'lettre.pdf'))..writeAsStringSync('pdf');
  }

  Future<int> messageWith(MessageStatus status, File file) async {
    final now = DateTime.now();
    final id = await messages.insert(
      OutgoingMessage(
        status: status,
        localPart: 'alex',
        displayName: 'Alex',
        domainSnapshot: 'example.org',
        sentAt: status == MessageStatus.sent
            ? now.subtract(const Duration(days: 90))
            : null,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await db.into(db.attachments).insert(
      AttachmentsCompanion.insert(
        messageId: id,
        fileName: 'lettre.pdf',
        mimeType: 'application/pdf',
        sizeBytes: 3,
        storedPath: Value(file.path),
      ),
    );
    return id;
  }

  test('deleting a message deletes its files and folder', () async {
    final file = await storedFile('one');
    final id = await messageWith(MessageStatus.draft, file);

    await messages.delete(id);

    expect(file.existsSync(), isFalse);
    expect(file.parent.existsSync(), isFalse);
  });

  test('clearing the sent log and retention delete files too', () async {
    final old = await storedFile('old');
    final kept = await storedFile('kept');
    await messageWith(MessageStatus.sent, old);
    await messageWith(MessageStatus.draft, kept);

    expect(await messages.pruneSentOlderThan(30), 1);
    expect(old.existsSync(), isFalse);

    await messages.deleteAllSent();
    expect(kept.existsSync(), isTrue, reason: 'drafts are not sent mail');
  });

  test('the sweep removes only old, unreferenced folders', () async {
    final orphan = await storedFile('orphan');
    final used = await storedFile('used');
    final fresh = await storedFile('fresh');

    final removed = await AttachmentRepository.sweepFolder(
      store,
      {used.path},
      olderThan: Duration.zero,
    );
    expect(removed, 2);
    expect(orphan.existsSync(), isFalse);
    expect(used.existsSync(), isTrue);
    expect(fresh.existsSync(), isFalse);

    final young = await storedFile('young');
    await AttachmentRepository.sweepFolder(
      store,
      const {},
      olderThan: const Duration(hours: 1),
    );
    expect(young.existsSync(), isTrue);
  });
}
