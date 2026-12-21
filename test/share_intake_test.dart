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
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

/// A share must wait for a composer rather than be lost while none is ready.
void main() {
  SharedMediaFile text(String value) =>
      SharedMediaFile(path: value, type: SharedMediaType.text);

  test('a share that launched the app waits until it is taken', () async {
    final live = StreamController<List<SharedMediaFile>>.broadcast();
    addTearDown(live.close);
    ReceiveSharingIntent.setMockValues(
      initialMedia: [text('Bonjour')],
      mediaStream: live.stream,
    );
    final intake = ShareIntake()..start();
    await pumpEventQueue();

    expect(intake.pending.value?.text, 'Bonjour');
    expect(intake.take()?.text, 'Bonjour');
    expect(intake.take(), isNull, reason: 'taken only once');
  });

  test('a second share before the first is taken is kept too', () async {
    final live = StreamController<List<SharedMediaFile>>.broadcast();
    addTearDown(live.close);
    ReceiveSharingIntent.setMockValues(
      initialMedia: [text('un')],
      mediaStream: live.stream,
    );
    final intake = ShareIntake()..start();
    await pumpEventQueue();
    live.add([text('deux')]);
    await pumpEventQueue();

    expect(intake.take()?.text, 'un\ndeux');
  });

  test('an HTML file opened with the app arrives as a file', () async {
    final dir = await Directory.systemTemp.createTemp('share');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/1234')..writeAsStringSync('<html>');
    ReceiveSharingIntent.setMockValues(
      initialMedia: [
        SharedMediaFile(
          path: file.path,
          type: SharedMediaType.text,
          mimeType: 'text/html',
        ),
      ],
      mediaStream: const Stream.empty(),
    );
    final intake = ShareIntake()..start();
    await pumpEventQueue();

    final content = intake.take()!;
    expect(content.text, isNull, reason: 'the path is not the body text');
    expect(content.files.single.path, file.path);
    expect(content.isHtml(content.files.single), isTrue);
  });
}
