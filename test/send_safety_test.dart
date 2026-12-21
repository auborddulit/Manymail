// MailGyver - a fork of Manymail.
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mailgyver/data/models/mail_domain.dart';
import 'package:mailgyver/data/models/outgoing_message.dart';
import 'package:mailgyver/smtp/message_composer.dart';
import 'package:mailgyver/smtp/send_service.dart';
import 'package:mailgyver/smtp/smtp_failure.dart';

/// Small protections on the send path: no duplicate copies, no command
/// smuggling through an address, no blind retry once the message is out.
void main() {
  MailDomain domainOn(int port) => MailDomain(
    id: 1,
    label: 'Fake',
    domain: 'example.com',
    host: '127.0.0.1',
    port: port,
    security: SmtpSecurity.none,
    authMode: SmtpAuthMode.none,
    username: '',
    credentialKeyId: 'test-key',
    allowInsecureCertificate: false,
    timeoutSeconds: 10,
    isDefault: true,
    sortOrder: 0,
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
  );

  OutgoingMessage message({
    List<String> to = const ['someone@example.com'],
    List<String> bcc = const [],
  }) {
    final now = DateTime.now();
    return OutgoingMessage(
      status: MessageStatus.draft,
      domainId: 1,
      domainSnapshot: 'example.com',
      localPart: 'hello',
      displayName: 'Alex',
      to: to,
      bcc: bcc,
      subject: 'Hello',
      bodyPlain: 'Body text',
      createdAt: now,
      updatedAt: now,
    );
  }

  test('an address in both To and Bcc gets one copy', () async {
    final built = await const MessageComposer().build(
      message(to: ['a@x.com', 'B@y.com'], bcc: ['b@y.com', ' a@x.com']),
    );
    expect(built.recipients, ['a@x.com', 'B@y.com']);
  });

  test('an address hiding a line break is refused before connecting',
      () async {
    // Port 9 is never contacted: the check happens first.
    final outcome = await const SendService().send(
      message: message(to: ['a@x.com>\r\nRCPT TO:<evil@y.com']),
      domain: domainOn(9),
    );
    expect(outcome.success, isFalse);
    expect(outcome.failure?.kind, SmtpFailureKind.permanent);
    expect(outcome.transcript, isEmpty);
  });

  test('a connection lost after the final dot is not retried', () async {
    // A server that takes the whole message and then hangs up without a
    // verdict: it may or may not have queued it.
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(server.close);
    server.listen((socket) {
      var inData = false;
      socket.write('220 ready\r\n');
      utf8.decoder.bind(socket).transform(const LineSplitter()).listen((
        line,
      ) {
        if (inData) {
          if (line == '.') socket.destroy();
          return;
        }
        if (line == 'DATA') {
          inData = true;
          socket.write('354 go ahead\r\n');
        } else {
          socket.write('250 ok\r\n');
        }
      });
    });

    final outcome = await const SendService().send(
      message: message(),
      domain: domainOn(server.port),
    );

    expect(outcome.success, isFalse);
    expect(outcome.failure?.stage, SmtpStage.data);
    expect(outcome.isRetryable, isFalse);
    expect(outcome.failure?.summary, contains('may have received'));
  });
}
