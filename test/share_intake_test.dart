// MailGyver - a fork of Manymail.
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import 'dart:async';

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
}
