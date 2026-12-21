// MailGyver - a fork of Manymail.
// Copyright (C) 2026 Bunny Pranav
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

/// Something shared into MailGyver from another app.
class SharedContent {
  const SharedContent({this.files = const [], this.text});

  /// Files to attach.
  final List<File> files;

  /// Text shared instead of (or alongside) files, used as the body.
  final String? text;

  bool get isEmpty => files.isEmpty && (text?.trim().isEmpty ?? true);

  /// Both shares in one, for a second share arriving before the first was
  /// taken.
  SharedContent merge(SharedContent other) => SharedContent(
    files: [...files, ...other.files],
    text: [?text, ?other.text].join('\n').ifEmptyNull,
  );
}

extension on String {
  String? get ifEmptyNull => isEmpty ? null : this;
}

/// Receives share-sheet intents.
///
/// Android hands shared files over as paths in a temporary cache directory,
/// which it is free to clear. The attachment repository copies them into app
/// storage immediately, so a draft that sits overnight still has its files.
class ShareIntake {
  ShareIntake({ReceiveSharingIntent? intent})
    : _intent = intent ?? ReceiveSharingIntent.instance;

  final ReceiveSharingIntent _intent;

  /// A share waiting for a composer to take it.
  ///
  /// Shares are collected here, app-wide, from the moment the app starts,
  /// rather than by the composer itself: a composer that is still loading,
  /// or not on screen at all, would otherwise miss them.
  final ValueNotifier<SharedContent?> pending = ValueNotifier(null);

  // Lives as long as the app: shares can arrive at any time.
  // ignore: cancel_subscriptions
  StreamSubscription<SharedContent>? _subscription;

  /// Starts collecting shares: the one that launched the app, then any that
  /// arrive while it runs. Safe to call more than once.
  void start() {
    if (_subscription != null) return;
    _subscription = stream().listen(_hold, onError: (_) {});
    unawaited(initial().then((c) {
      if (c != null) _hold(c);
    }));
  }

  void _hold(SharedContent content) {
    if (content.isEmpty) return;
    final waiting = pending.value;
    pending.value = waiting == null ? content : waiting.merge(content);
  }

  /// Hands the waiting share to the caller, once.
  SharedContent? take() {
    final content = pending.value;
    pending.value = null;
    return content;
  }

  /// Content shared while the app was not running.
  Future<SharedContent?> initial() async {
    try {
      final media = await _intent.getInitialMedia();
      return _toContent(media);
    } catch (_) {
      // A share that cannot be read is not worth crashing the app over.
      return null;
    }
  }

  /// Content shared while the app is already open.
  Stream<SharedContent> stream() =>
      _intent.getMediaStream().map(_toContent).where((c) => !c.isEmpty);

  /// Tells the platform the share has been consumed, so reopening the app
  /// does not attach the same files again.
  Future<void> markHandled() async {
    try {
      await _intent.reset();
    } catch (_) {
      // Nothing useful to do if the platform refuses.
    }
  }

  SharedContent _toContent(List<SharedMediaFile> media) {
    final files = <File>[];
    final texts = <String>[];

    for (final item in media) {
      if (item.type == SharedMediaType.text ||
          item.type == SharedMediaType.url) {
        // For text and URL shares the "path" is the content itself.
        texts.add(item.path);
        continue;
      }
      final file = File(item.path);
      if (file.existsSync()) files.add(file);
    }

    return SharedContent(
      files: files,
      text: texts.isEmpty ? null : texts.join('\n'),
    );
  }
}
