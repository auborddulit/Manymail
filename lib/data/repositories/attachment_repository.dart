// MailGyver - a fork of Manymail.
// Copyright (C) 2026 Bunny Pranav
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import 'dart:io';

import 'package:drift/drift.dart';
import 'package:mime/mime.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../attachment_files.dart';
import '../db/database.dart';
import '../models/message_attachment.dart';

/// Stores attachment files and their records.
///
/// Picked files are **copied** into app storage rather than referenced in
/// place: the content URI a picker hands back is short-lived, and a draft may
/// sit for days before it is sent.
class AttachmentRepository {
  AttachmentRepository(this._db);

  final MailGyverDatabase _db;

  static const Uuid _uuid = Uuid();

  /// Everything attached to one message.
  Future<List<MessageAttachment>> forMessage(int messageId) async {
    final rows = await (_db.select(
      _db.attachments,
    )..where((a) => a.messageId.equals(messageId))).get();
    return rows.map(_toModel).toList();
  }

  /// Copies [source] into app storage and records it against [messageId].
  ///
  /// [inline] marks an image the HTML body references; it gets a `Content-ID`
  /// so the body can point at it with `cid:`.
  Future<MessageAttachment> add({
    required int messageId,
    required File source,
    String? fileName,
    bool inline = false,
  }) async {
    final name = fileName ?? p.basename(source.path);
    final directory = await _attachmentDirectory();

    // A folder per attachment keeps the original filename usable even when two
    // attachments share it.
    final id = _uuid.v4();
    final folder = Directory(p.join(directory.path, id));
    await folder.create(recursive: true);
    final stored = await source.copy(p.join(folder.path, name));

    final attachment = MessageAttachment(
      messageId: messageId,
      fileName: name,
      mimeType: _mimeTypeOf(name, stored),
      sizeBytes: await stored.length(),
      storedPath: stored.path,
      contentId: inline ? '$id@manymail' : null,
      isInline: inline,
    );

    final rowId = await _db
        .into(_db.attachments)
        .insert(
          AttachmentsCompanion.insert(
            messageId: messageId,
            fileName: attachment.fileName,
            mimeType: attachment.mimeType,
            sizeBytes: attachment.sizeBytes,
            storedPath: Value(attachment.storedPath),
            contentId: Value(attachment.contentId),
            isInline: Value(attachment.isInline),
          ),
        );
    return attachment.copyWith(id: rowId);
  }

  /// Removes the record and the stored bytes.
  Future<void> remove(MessageAttachment attachment) async {
    final id = attachment.id;
    if (id != null) {
      await (_db.delete(_db.attachments)..where((a) => a.id.equals(id))).go();
    }
    await _deleteFile(attachment.storedPath);
  }

  /// Discards the bytes of a sent message's attachments while keeping the
  /// record of what was attached.
  ///
  /// The sent log stays honest about names, sizes and types without the app
  /// quietly hoarding every file ever sent.
  Future<void> discardFilesFor(int messageId) async {
    final attachments = await forMessage(messageId);
    for (final attachment in attachments) {
      await _deleteFile(attachment.storedPath);
    }
    await (_db.update(
      _db.attachments,
    )..where((a) => a.messageId.equals(messageId))).write(
      const AttachmentsCompanion(storedPath: Value(null)),
    );
  }

  /// Copies every attachment of [fromMessageId] onto [toMessageId], for
  /// "duplicate" and "resend".
  Future<void> copyAll({
    required int fromMessageId,
    required int toMessageId,
  }) async {
    for (final attachment in await forMessage(fromMessageId)) {
      final path = attachment.storedPath;
      if (path == null) continue;
      final source = File(path);
      if (!source.existsSync()) continue;
      await add(
        messageId: toMessageId,
        source: source,
        fileName: attachment.fileName,
        inline: attachment.isInline,
      );
    }
  }

  Future<Directory> _attachmentDirectory() async {
    final base = await getApplicationDocumentsDirectory();
    final directory = Directory(p.join(base.path, 'attachments'));
    if (!directory.existsSync()) await directory.create(recursive: true);
    return directory;
  }

  Future<void> _deleteFile(String? path) => deleteStoredFile(path);

  /// Deletes stored files no attachment record points to any more.
  ///
  /// They are left behind when the app is killed between copying a file and
  /// recording it, or between deleting a message and its files. Folders
  /// younger than [olderThan] are skipped, so a file being attached right now
  /// is not swept away under the composer. Returns how many were removed.
  Future<int> sweepOrphanFiles({
    Duration olderThan = const Duration(hours: 1),
  }) async {
    final directory = await _attachmentDirectory();
    final rows = await (_db.selectOnly(_db.attachments)
          ..addColumns([_db.attachments.storedPath]))
        .get();
    final referenced = {
      for (final row in rows)
        if (row.read(_db.attachments.storedPath) case final path?)
          p.normalize(path),
    };
    return sweepFolder(directory, referenced, olderThan: olderThan);
  }

  /// The sweep itself, apart from where the folder lives, so it can be
  /// tested on a temporary directory.
  static Future<int> sweepFolder(
    Directory directory,
    Set<String> referenced, {
    required Duration olderThan,
  }) async {
    final cutoff = DateTime.now().subtract(olderThan);
    var removed = 0;
    for (final entry in directory.listSync()) {
      if (entry is! Directory) continue;
      try {
        if (entry.statSync().modified.isAfter(cutoff)) continue;
        final files = entry.listSync();
        final inUse = files.any((f) => referenced.contains(p.normalize(f.path)));
        if (inUse) continue;
        await entry.delete(recursive: true);
        removed++;
      } catch (_) {
        // Try again next start.
      }
    }
    return removed;
  }

  /// Sniffs the type from the file's magic bytes, falling back to its
  /// extension, then to a generic binary type.
  String _mimeTypeOf(String name, File file) {
    List<int>? header;
    try {
      final raw = file.openSync();
      header = raw.readSync(defaultMagicNumbersMaxLength);
      raw.closeSync();
    } catch (_) {
      header = null;
    }
    return lookupMimeType(name, headerBytes: header) ??
        'application/octet-stream';
  }

  MessageAttachment _toModel(AttachmentRow row) => MessageAttachment(
    id: row.id,
    messageId: row.messageId,
    fileName: row.fileName,
    mimeType: row.mimeType,
    sizeBytes: row.sizeBytes,
    storedPath: row.storedPath,
    contentId: row.contentId,
    isInline: row.isInline,
  );
}
