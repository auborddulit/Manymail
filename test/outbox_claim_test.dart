// MailGyver - a fork of Manymail.
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mailgyver/data/db/database.dart';
import 'package:mailgyver/data/models/outgoing_message.dart';
import 'package:mailgyver/data/repositories/message_repository.dart';
import 'package:mailgyver/smtp/smtp_failure.dart';

/// The claim is what stops one message from going out twice when the
/// background worker and the app reach for it at the same time.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late MailGyverDatabase db;
  late MessageRepository repo;

  setUp(() {
    db = MailGyverDatabase.forTesting(NativeDatabase.memory());
    repo = MessageRepository(db);
  });
  tearDown(() => db.close());

  OutgoingMessage message(MessageStatus status, {DateTime? updatedAt}) {
    final now = DateTime.now();
    return OutgoingMessage(
      status: status,
      localPart: 'alex',
      displayName: 'Alex',
      domainSnapshot: 'example.org',
      to: const ['reader@example.net'],
      subject: 'Lettre',
      createdAt: now,
      updatedAt: updatedAt ?? now,
    );
  }

  test('only the first of two senders claims a queued message', () async {
    final id = await repo.insert(message(MessageStatus.queued));
    final stored = (await repo.getById(id))!;

    final results = await Future.wait([
      repo.claimForSending(stored),
      repo.claimForSending(stored),
    ]);

    expect(results.where((r) => r == id), hasLength(1));
    expect(results.where((r) => r == null), hasLength(1));
    expect((await repo.getById(id))!.status, MessageStatus.sending);
  });

  test('a claim fails when the status changed since it was read', () async {
    final id = await repo.insert(message(MessageStatus.queued));
    final stale = (await repo.getById(id))!;
    await repo.save(stale.copyWith(status: MessageStatus.sent));

    expect(await repo.claimForSending(stale), isNull);
    expect((await repo.getById(id))!.status, MessageStatus.sent);
  });

  test('a message never saved is inserted already claimed', () async {
    final id = await repo.claimForSending(message(MessageStatus.draft));
    expect(id, isNotNull);
    expect((await repo.getById(id!))!.status, MessageStatus.sending);
  });

  test('an old interrupted send is settled as failed, not retried', () async {
    final old = DateTime.now().subtract(const Duration(hours: 2));
    final stuck = await repo.insert(
      message(MessageStatus.sending, updatedAt: old),
    );
    final running = await repo.insert(message(MessageStatus.sending));

    expect(await repo.recoverInterruptedSends(), 1);

    final settled = (await repo.getById(stuck))!;
    expect(settled.status, MessageStatus.failed);
    expect(settled.lastError, contains('interrupted'));
    expect(
      SmtpFailure.fromFailureCode(settled.failureCode)?.problem,
      SendProblem.interrupted,
    );
    expect((await repo.getById(running))!.status, MessageStatus.sending);
  });
}
