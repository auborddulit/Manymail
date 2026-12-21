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
import 'package:flutter/services.dart';

/// Something shared into MailGyver from another app.
class SharedContent {
  const SharedContent({
    this.files = const [],
    this.text,
    this.htmlPaths = const {},
  });

  /// Files to attach.
  final List<File> files;

  /// Those of [files] that Android said are HTML, whatever their name.
  final Set<String> htmlPaths;

  /// Whether [file] is an HTML page, to be sent as the email rather than
  /// attached to it.
  bool isHtml(File file) => htmlPaths.contains(file.path) || isHtmlFile(file);

  /// Text shared instead of (or alongside) files, used as the body.
  final String? text;

  bool get isEmpty => files.isEmpty && (text?.trim().isEmpty ?? true);

  /// Both shares in one, for a second share arriving before the first was
  /// taken.
  SharedContent merge(SharedContent other) => SharedContent(
    files: [...files, ...other.files],
    htmlPaths: {...htmlPaths, ...other.htmlPaths},
    text: [?text, ?other.text].join('\n').ifEmptyNull,
  );
}

extension on String {
  String? get ifEmptyNull => isEmpty ? null : this;
}

/// Whether [file] is an HTML page, to be sent as the email rather than
/// attached to it.
bool isHtmlFile(File file) {
  final name = file.path.toLowerCase();
  return name.endsWith('.html') || name.endsWith('.htm');
}

/// One shared item as Android describes it: `path`, `name` and `mimeType` for
/// a file already copied into the app's cache, or `text`.
typedef SharedItem = Map<String, String?>;

/// Where shares come from. The app's own Android code in normal use
/// (`MainActivity.kt`); a stand-in in tests.
abstract interface class ShareSource {
  /// What the app was launched with, if anything.
  Future<List<SharedItem>> initial();

  /// What is shared while the app runs.
  Stream<List<SharedItem>> events();

  /// Forgets the launch share, so it is not taken twice.
  Future<void> reset();
}

/// The channel to `MainActivity.kt`, which copies every shared file into the
/// cache whatever app or storage it comes from.
class PlatformShareSource implements ShareSource {
  const PlatformShareSource();

  static const _methods = MethodChannel('mailgyver/share');
  static const _events = EventChannel('mailgyver/share/events');

  @override
  Future<List<SharedItem>> initial() async =>
      _items(await _methods.invokeMethod<List<Object?>>('initial'));

  @override
  Stream<List<SharedItem>> events() =>
      _events.receiveBroadcastStream().map((e) => _items(e as List<Object?>?));

  @override
  Future<void> reset() => _methods.invokeMethod<void>('reset');

  static List<SharedItem> _items(List<Object?>? raw) => [
    for (final item in raw ?? const <Object?>[])
      if (item is Map) item.cast<String, String?>(),
  ];
}

/// Receives share-sheet and "Open with" intents.
///
/// Android's own code has already copied shared files into the cache, which
/// the system is free to clear. The attachment repository copies them into
/// app storage at once, so a draft that sits overnight still has its files.
class ShareIntake {
  ShareIntake({this._source = const PlatformShareSource()});

  final ShareSource _source;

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
      return toContent(await _source.initial());
    } catch (_) {
      // A share that cannot be read is not worth crashing the app over.
      return null;
    }
  }

  /// Content shared while the app is already open.
  Stream<SharedContent> stream() =>
      _source.events().map(toContent).where((c) => !c.isEmpty);

  /// Tells the platform the share has been consumed, so reopening the app
  /// does not attach the same files again.
  Future<void> markHandled() async {
    try {
      await _source.reset();
    } catch (_) {
      // Nothing useful to do if the platform refuses.
    }
  }

  /// Sorts shared items into files and text.
  @visibleForTesting
  static SharedContent toContent(List<SharedItem> items) {
    final files = <File>[];
    final texts = <String>[];
    final htmlPaths = <String>{};

    for (final item in items) {
      final text = item['text'];
      if (text != null && text.trim().isNotEmpty) texts.add(text);

      final path = item['path'];
      if (path == null) continue;
      final file = File(path);
      if (!file.existsSync()) continue;
      files.add(file);
      final type = item['mimeType'] ?? '';
      if (type.startsWith('text/html') ||
          type.startsWith('application/xhtml+xml')) {
        htmlPaths.add(file.path);
      }
    }

    return SharedContent(
      files: files,
      htmlPaths: htmlPaths,
      text: texts.isEmpty ? null : texts.join('\n'),
    );
  }
}
