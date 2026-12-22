// MailGyver - a fork of Manymail.
// Copyright (C) 2026 Bunny Pranav
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import 'dart:convert';

import 'package:drift/drift.dart';

import '../../smtp/smtp_failure.dart';
import '../attachment_files.dart';
import '../db/database.dart';
import '../models/outgoing_message.dart';

/// Reads and writes drafts, outbox entries and the sent log.
///
/// All three live in one table, separated by [MessageStatus]; this class is the
/// only thing that knows that.
class MessageRepository {
  MessageRepository(this._db);

  final MailGyverDatabase _db;

  // ----------------------------------------------------------------- queries

  Stream<List<OutgoingMessage>> watchByStatus(MessageStatus status) =>
      (_db.select(_db.messages)
            ..where((m) => m.status.equalsValue(status))
            ..orderBy([
              (m) => OrderingTerm(
                expression: m.updatedAt,
                mode: OrderingMode.desc,
              ),
            ]))
          .watch()
          .map((rows) => rows.map(_toModel).toList());

  /// Everything in the outbox: queued, in flight, or permanently failed.
  Stream<List<OutgoingMessage>> watchOutbox() =>
      (_db.select(_db.messages)
            ..where(
              (m) => m.status.isIn([
                MessageStatus.queued.index,
                MessageStatus.sending.index,
                MessageStatus.failed.index,
              ]),
            )
            ..orderBy([
              (m) => OrderingTerm(expression: m.createdAt),
            ]))
          .watch()
          .map((rows) => rows.map(_toModel).toList());

  /// The sent log, newest first, optionally filtered by a search term.
  ///
  /// The search covers recipients, subject, body and the From identity, so
  /// "billing" finds messages sent *from* `billing@` as well as *to* it.
  Stream<List<OutgoingMessage>> watchSent({String query = ''}) {
    final select = _db.select(_db.messages)
      ..where((m) => m.status.equalsValue(MessageStatus.sent))
      ..orderBy([
        (m) => OrderingTerm(expression: m.sentAt, mode: OrderingMode.desc),
      ]);

    final term = query.trim().toLowerCase();
    if (term.isEmpty) return select.watch().map(_mapRows);

    // Filtering in Dart keeps the match rules identical to what the UI shows
    // and avoids LIKE-escaping the user's input.
    return select.watch().map(
      (rows) => rows.map(_toModel).where((m) => _matches(m, term)).toList(),
    );
  }

  /// Every address this phone has sent to, most recent first, with when.
  ///
  /// Reads only the recipient columns, so a long history of heavy newsletters
  /// stays cheap to search while typing.
  Stream<List<UsedAddress>> watchUsedAddresses() {
    final query = _db.selectOnly(_db.messages)
      ..addColumns([
        _db.messages.toAddresses,
        _db.messages.ccAddresses,
        _db.messages.bccAddresses,
        _db.messages.sentAt,
      ])
      ..where(_db.messages.status.equalsValue(MessageStatus.sent))
      ..orderBy([
        OrderingTerm(expression: _db.messages.sentAt, mode: OrderingMode.desc),
      ]);

    return query.watch().map((rows) {
      final seen = <String>{};
      final used = <UsedAddress>[];
      for (final row in rows) {
        final when = row.read(_db.messages.sentAt);
        for (final column in [
          _db.messages.toAddresses,
          _db.messages.ccAddresses,
          _db.messages.bccAddresses,
        ]) {
          for (final address in _decodeList(row.read(column) ?? '[]')) {
            if (seen.add(address.toLowerCase())) {
              used.add(UsedAddress(address: address, lastSent: when));
            }
          }
        }
      }
      return used;
    });
  }

  List<OutgoingMessage> _mapRows(List<MessageRow> rows) =>
      rows.map(_toModel).toList();

  bool _matches(OutgoingMessage message, String term) =>
      message.subject.toLowerCase().contains(term) ||
      message.bodyPlain.toLowerCase().contains(term) ||
      message.fromHeader.toLowerCase().contains(term) ||
      message.allRecipients.any((r) => r.toLowerCase().contains(term));

  Future<OutgoingMessage?> getById(int id) async {
    final row = await (_db.select(
      _db.messages,
    )..where((m) => m.id.equals(id))).getSingleOrNull();
    return row == null ? null : _toModel(row);
  }

  // ------------------------------------------------------------------ writes

  /// Inserts a new message, returning its id.
  Future<int> insert(OutgoingMessage message) =>
      _db.into(_db.messages).insert(_toCompanion(message, forInsert: true));

  /// Updates an existing message. Returns the id either way, inserting when
  /// the message has none yet — which is what draft autosave needs.
  Future<int> save(OutgoingMessage message) async {
    final id = message.id;
    if (id == null) return insert(message);
    await (_db.update(_db.messages)..where((m) => m.id.equals(id))).write(
      _toCompanion(message.copyWith(updatedAt: DateTime.now())),
    );
    return id;
  }

  /// Marks [message] as in flight, but only if nobody else got there first.
  ///
  /// The row is switched to `sending` only while it still has the status the
  /// caller read, in one UPDATE. Two senders racing for the same message (the
  /// background worker and a tap on "Retry", say) cannot both win, so the
  /// message cannot go out twice. Returns the id of the claimed row, or null
  /// when the message was already taken or has changed under the caller.
  Future<int?> claimForSending(OutgoingMessage message) async {
    final claimed = message.copyWith(
      status: MessageStatus.sending,
      updatedAt: DateTime.now(),
    );
    final id = message.id;
    if (id == null) return insert(claimed);
    final changed =
        await (_db.update(_db.messages)..where(
              (m) => m.id.equals(id) & m.status.equalsValue(message.status),
            ))
            .write(_toCompanion(claimed));
    return changed == 1 ? id : null;
  }

  /// Takes a queued or failed message back to drafts, so it can be edited.
  ///
  /// Like [claimForSending], this only happens while the row still has the
  /// status the caller read: a message the worker has just started sending
  /// is left alone. Returns the reopened message, or null.
  Future<OutgoingMessage?> reopenAsDraft(OutgoingMessage message) async {
    final id = message.id;
    if (id == null) return null;
    final changed =
        await (_db.update(_db.messages)..where(
              (m) => m.id.equals(id) & m.status.equalsValue(message.status),
            ))
            .write(
              MessagesCompanion(
                status: const Value(MessageStatus.draft),
                nextRetryAt: const Value(null),
                updatedAt: Value(DateTime.now()),
              ),
            );
    return changed == 1 ? getById(id) : null;
  }

  /// Settles messages left "sending" by a run that never finished.
  ///
  /// A send can be cut short by the system killing the app or the background
  /// task. Nobody can tell afterwards whether the server took the message, so
  /// it is not retried on its own: it is marked failed with an explanation,
  /// and the user decides whether to send it again. Only rows untouched for
  /// [olderThan] are considered, so a send still running elsewhere is left
  /// alone. Returns how many messages were settled.
  Future<int> recoverInterruptedSends({
    Duration olderThan = const Duration(minutes: 30),
  }) {
    final cutoff = DateTime.now().subtract(olderThan);
    return (_db.update(_db.messages)..where(
          (m) =>
              m.status.equalsValue(MessageStatus.sending) &
              m.updatedAt.isSmallerThanValue(cutoff),
        ))
        .write(
          MessagesCompanion(
            status: const Value(MessageStatus.failed),
            updatedAt: Value(DateTime.now()),
            nextRetryAt: const Value(null),
            lastError: const Value(
              'The send was interrupted and it is not known whether the '
              'server received the message. Check with a recipient before '
              'sending it again.',
            ),
            failureCode: Value(SendProblem.interrupted.failureCode),
          ),
        );
  }

  Future<void> delete(int id) => _deleteWhere((m) => m.id.equals(id));

  Future<void> deleteAllSent() =>
      _deleteWhere((m) => m.status.equalsValue(MessageStatus.sent));

  /// Applies retention, deleting sent messages older than [days].
  ///
  /// A [days] of 0 means keep everything.
  Future<int> pruneSentOlderThan(int days) async {
    if (days <= 0) return 0;
    final cutoff = DateTime.now().subtract(Duration(days: days));
    return _deleteWhere(
      (m) =>
          m.status.equalsValue(MessageStatus.sent) &
          m.sentAt.isSmallerThanValue(cutoff),
    );
  }

  /// Deletes the matching messages together with their attachment files.
  ///
  /// The database drops the attachment records on its own (cascade), but not
  /// the files on disk, so their paths are collected first and the files
  /// removed once the rows are gone.
  Future<int> _deleteWhere(
    Expression<bool> Function($MessagesTable m) filter,
  ) async {
    final (count, paths) = await _db.transaction(() async {
      final ids = await (_db.selectOnly(_db.messages)
            ..addColumns([_db.messages.id])
            ..where(filter(_db.messages)))
          .map((row) => row.read(_db.messages.id)!)
          .get();
      if (ids.isEmpty) return (0, const <String>[]);
      final paths = await (_db.selectOnly(_db.attachments)
            ..addColumns([_db.attachments.storedPath])
            ..where(_db.attachments.messageId.isIn(ids)))
          .map((row) => row.read(_db.attachments.storedPath))
          .get();
      final count = await (_db.delete(
        _db.messages,
      )..where((m) => m.id.isIn(ids))).go();
      return (count, paths.nonNulls.toList());
    });
    for (final path in paths) {
      await deleteStoredFile(path);
    }
    return count;
  }

  // ------------------------------------------------------------------ mapping

  MessagesCompanion _toCompanion(
    OutgoingMessage m, {
    bool forInsert = false,
  }) => MessagesCompanion(
    id: forInsert || m.id == null ? const Value.absent() : Value(m.id!),
    status: Value(m.status),
    domainId: Value(m.domainId),
    domainSnapshot: Value(m.domainSnapshot),
    hostSnapshot: Value(m.hostSnapshot),
    domainLabelSnapshot: Value(m.domainLabelSnapshot),
    localPart: Value(m.localPart),
    displayName: Value(m.displayName),
    replyTo: Value(m.replyTo),
    toAddresses: Value(jsonEncode(m.to)),
    ccAddresses: Value(jsonEncode(m.cc)),
    bccAddresses: Value(jsonEncode(m.bcc)),
    subject: Value(m.subject),
    bodyHtml: Value(m.bodyHtml),
    bodyPlain: Value(m.bodyPlain),
    bodyDeltaJson: Value(m.bodyDeltaJson),
    isHtml: Value(m.isHtml),
    customHeaders: Value(jsonEncode(m.customHeaders)),
    createdAt: Value(m.createdAt),
    updatedAt: Value(m.updatedAt),
    sentAt: Value(m.sentAt),
    lastError: Value(m.lastError),
    lastResponseLine: Value(m.lastResponseLine),
    failureCode: Value(m.failureCode),
    retryCount: Value(m.retryCount),
    nextRetryAt: Value(m.nextRetryAt),
    messageId: Value(m.messageId),
    transcript: Value(m.transcript),
  );

  OutgoingMessage _toModel(MessageRow row) => OutgoingMessage(
    id: row.id,
    status: row.status,
    domainId: row.domainId,
    domainSnapshot: row.domainSnapshot,
    hostSnapshot: row.hostSnapshot,
    domainLabelSnapshot: row.domainLabelSnapshot,
    localPart: row.localPart,
    displayName: row.displayName,
    replyTo: row.replyTo,
    to: _decodeList(row.toAddresses),
    cc: _decodeList(row.ccAddresses),
    bcc: _decodeList(row.bccAddresses),
    subject: row.subject,
    bodyHtml: row.bodyHtml,
    bodyPlain: row.bodyPlain,
    bodyDeltaJson: row.bodyDeltaJson,
    isHtml: row.isHtml,
    customHeaders: _decodeMap(row.customHeaders),
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
    sentAt: row.sentAt,
    lastError: row.lastError,
    lastResponseLine: row.lastResponseLine,
    failureCode: row.failureCode,
    retryCount: row.retryCount,
    nextRetryAt: row.nextRetryAt,
    messageId: row.messageId,
    transcript: row.transcript,
  );

  /// Tolerates malformed JSON rather than making a row unreadable.
  List<String> _decodeList(String json) {
    try {
      final decoded = jsonDecode(json);
      if (decoded is! List) return const [];
      return decoded.map((e) => e.toString()).toList();
    } catch (_) {
      return const [];
    }
  }

  Map<String, String> _decodeMap(String json) {
    try {
      final decoded = jsonDecode(json);
      if (decoded is! Map) return const {};
      return decoded.map((k, v) => MapEntry(k.toString(), v.toString()));
    } catch (_) {
      return const {};
    }
  }
}

/// An address already sent to, for the suggestions under "To".
class UsedAddress {
  const UsedAddress({required this.address, this.lastSent});

  final String address;
  final DateTime? lastSent;
}
