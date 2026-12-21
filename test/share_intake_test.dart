// MailGyver - a fork of Manymail.
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mailgyver/data/share_intake.dart';

/// Stands in for the app's Android code.
class _FakeSource implements ShareSource {
  _FakeSource(this.launch) {
    addTearDown(live.close);
  }

  List<SharedItem> launch;

  // Closed by the tear-down registered above.
  // ignore: close_sinks
  final StreamController<List<SharedItem>> live =
      StreamController.broadcast();

  @override
  Future<List<SharedItem>> initial() async => launch;

  @override
  Stream<List<SharedItem>> events() => live.stream;

  @override
  Future<void> reset() async => launch = const [];
}

/// A share must wait for a composer rather than be lost while none is ready.
void main() {
  test('a share that launched the app waits until it is taken', () async {
    final source = _FakeSource([
      {'text': 'Bonjour'},
    ]);
    final intake = ShareIntake(source: source)..start();
    await pumpEventQueue();

    expect(intake.pending.value?.text, 'Bonjour');
    expect(intake.take()?.text, 'Bonjour');
    expect(intake.take(), isNull, reason: 'taken only once');
  });

  test('a second share before the first is taken is kept too', () async {
    final source = _FakeSource([
      {'text': 'un'},
    ]);
    final intake = ShareIntake(source: source)..start();
    await pumpEventQueue();
    source.live.add([
      {'text': 'deux'},
    ]);
    await pumpEventQueue();

    expect(intake.take()?.text, 'un\ndeux');
  });

  test('a copied file arrives as a file, HTML told by its type', () async {
    final dir = await Directory.systemTemp.createTemp('share');
    addTearDown(() => dir.delete(recursive: true));
    final html = File('${dir.path}/lettre')..writeAsStringSync('<html>');
    final pdf = File('${dir.path}/devis.pdf')..writeAsStringSync('%PDF');

    final content = ShareIntake.toContent([
      {'path': html.path, 'name': 'lettre', 'mimeType': 'text/html'},
      {'path': pdf.path, 'name': 'devis.pdf', 'mimeType': 'application/pdf'},
      {'path': '${dir.path}/gone', 'name': 'gone', 'mimeType': 'text/plain'},
    ]);

    expect(content.text, isNull, reason: 'a path is never body text');
    expect(content.files.map((f) => f.path), [html.path, pdf.path]);
    expect(content.isHtml(content.files.first), isTrue);
    expect(content.isHtml(content.files.last), isFalse);
  });
}
