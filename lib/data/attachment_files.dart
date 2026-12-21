// MailGyver - a fork of Manymail.
// Copyright (C) 2026 Bunny Pranav
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import 'dart:io';

/// Deletes one stored attachment file, and its per-attachment folder once
/// that is empty.
///
/// Never throws: a file that cannot be deleted is not worth failing a send or
/// a deletion over, and the startup sweep will try again.
Future<void> deleteStoredFile(String? path) async {
  if (path == null) return;
  final file = File(path);
  try {
    if (file.existsSync()) await file.delete();
    final folder = file.parent;
    if (folder.existsSync() && folder.listSync().isEmpty) {
      await folder.delete();
    }
  } catch (_) {
    // See above.
  }
}
