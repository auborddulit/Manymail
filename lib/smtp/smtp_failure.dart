// MailGyver - a fork of Manymail.
// Copyright (C) 2026 Bunny Pranav
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import 'dart:async';
import 'dart:io';

import 'smtp_transport.dart';

/// Where in the SMTP conversation something went wrong.
enum SmtpStage {
  connect,
  greeting,
  ehlo,
  startTls,
  authenticate,
  envelopeSender,
  recipient,
  data,
  quit;

  String get label => switch (this) {
    SmtpStage.connect => 'Connect',
    SmtpStage.greeting => 'Server greeting',
    SmtpStage.ehlo => 'EHLO',
    SmtpStage.startTls => 'STARTTLS',
    SmtpStage.authenticate => 'Authentication',
    SmtpStage.envelopeSender => 'Sender (MAIL FROM)',
    SmtpStage.recipient => 'Recipient (RCPT TO)',
    SmtpStage.data => 'Message data',
    SmtpStage.quit => 'Disconnect',
  };
}

/// The nature of a failure, which decides whether the outbox retries.
enum SmtpFailureKind {
  /// DNS, connection refused, timeout, dropped connection. Worth retrying.
  network,

  /// TLS handshake or certificate rejection. Retrying changes nothing until
  /// the configuration does.
  tls,

  /// A 4xx reply: the server is temporarily unable. Worth retrying.
  transient,

  /// A 5xx reply: the server refuses. Retrying will not help.
  permanent,

  /// Unclassifiable. Treated as permanent so the outbox never loops.
  unknown;

  bool get isRetryable =>
      this == SmtpFailureKind.network || this == SmtpFailureKind.transient;
}

/// A failure the app itself detected, rather than one the server reported.
///
/// The screens use it to pick the right explanation in the user's language.
enum SendProblem {
  /// The message has no recipient at all.
  noRecipients,

  /// An address holds characters that would break the SMTP command.
  unsafeAddress,

  /// The connection dropped after the message data went out: the server may
  /// have taken it.
  maybeDelivered,

  /// Another sender already holds this message.
  alreadySending,

  /// The domain the message was written for has been deleted.
  domainMissing,

  /// The app was stopped in the middle of a send: the server may have taken
  /// the message.
  interrupted;

  /// The stored code of a failure that is only this problem.
  String get failureCode => '${SmtpFailureKind.unknown.name}|'
      '${SmtpStage.data.name}|$name';
}

/// A failed SMTP operation, carrying the server's own words.
///
/// [serverResponse] is reproduced verbatim and is what the UI shows. It is
/// never rewritten or softened: when a server refuses a free-form sender, its
/// exact wording is the most useful thing the app can display.
class SmtpFailure implements Exception {
  SmtpFailure({
    required this.kind,
    required this.stage,
    required this.summary,
    this.code,
    this.serverResponse,
    this.transcript,
    this.rejectedAddress,
    this.problem,
  });

  /// Builds a failure from a negative reply.
  factory SmtpFailure.fromReply(
    SmtpReply reply, {
    required SmtpStage stage,
    String? transcript,
    String? rejectedAddress,
  }) => SmtpFailure(
    kind: reply.isTransient
        ? SmtpFailureKind.transient
        : reply.isPermanent
        ? SmtpFailureKind.permanent
        : SmtpFailureKind.unknown,
    stage: stage,
    summary: reply.message.isEmpty
        ? 'The server rejected the ${stage.label} step.'
        : reply.message,
    code: reply.code,
    serverResponse: reply.text,
    transcript: transcript,
    rejectedAddress: rejectedAddress,
  );

  final SmtpFailureKind kind;
  final SmtpStage stage;

  /// Short technical description, in English, for logs. Screens explain the
  /// failure in the user's language from [kind], [stage] and [problem].
  final String summary;

  /// The SMTP reply code, when the failure came from the server.
  final int? code;

  /// The server's reply, unmodified.
  final String? serverResponse;

  /// Redacted protocol transcript, shown behind the "details" expander.
  final String? transcript;

  /// The address the server refused, when the failure was address-specific.
  final String? rejectedAddress;

  /// Set when the app, not the server, found the problem.
  final SendProblem? problem;

  bool get isRetryable => kind.isRetryable;

  /// A short stored form of what kind of failure this is: kind, stage and
  /// problem. [fromFailureCode] reads it back.
  String get failureCode => '${kind.name}|${stage.name}|${problem?.name ?? ''}';

  /// Reads back [failureCode], with the server's stored reply. Null for a code this
  /// version does not know, so the screen falls back to the stored text.
  static SmtpFailure? fromFailureCode(String? code, {String? serverResponse}) {
    final parts = code?.split('|');
    if (parts == null || parts.length != 3) return null;
    final kind = SmtpFailureKind.values.where((k) => k.name == parts[0]);
    final stage = SmtpStage.values.where((s) => s.name == parts[1]);
    if (kind.isEmpty || stage.isEmpty) return null;
    return SmtpFailure(
      kind: kind.first,
      stage: stage.first,
      summary: '',
      serverResponse: serverResponse,
      problem: SendProblem.values.where((p) => p.name == parts[2]).firstOrNull,
    );
  }

  /// Whether this is the server refusing a sender identity it does not
  /// consider ours — the situation MailGyver is built to make visible.
  bool get isSenderRejection =>
      stage == SmtpStage.envelopeSender && kind == SmtpFailureKind.permanent;

  @override
  String toString() => code == null
      ? '${stage.label}: $summary'
      : '${stage.label}: $code $summary';
}

/// Turns any thrown object into a classified [SmtpFailure].
SmtpFailure classifyError(
  Object error, {
  required SmtpStage stage,
  String? transcript,
}) {
  if (error is SmtpFailure) return error;

  if (error is SmtpTransportException) {
    final cause = error.cause;
    return SmtpFailure(
      kind: switch (cause) {
        HandshakeException() => SmtpFailureKind.tls,
        CertificateException() => SmtpFailureKind.tls,
        TlsException() => SmtpFailureKind.tls,
        SocketException() => SmtpFailureKind.network,
        _ => SmtpFailureKind.network,
      },
      stage: stage,
      summary: error.message,
      transcript: transcript,
    );
  }

  if (error is HandshakeException ||
      error is CertificateException ||
      error is TlsException) {
    return SmtpFailure(
      kind: SmtpFailureKind.tls,
      stage: stage,
      summary: 'TLS failed: ${_briefly(error)}',
      transcript: transcript,
    );
  }

  if (error is SocketException) {
    return SmtpFailure(
      kind: SmtpFailureKind.network,
      stage: stage,
      summary: 'Network error: ${error.message}',
      transcript: transcript,
    );
  }

  if (error is TimeoutException) {
    return SmtpFailure(
      kind: SmtpFailureKind.network,
      stage: stage,
      summary: 'Timed out waiting for the server.',
      transcript: transcript,
    );
  }

  return SmtpFailure(
    kind: SmtpFailureKind.unknown,
    stage: stage,
    summary: _briefly(error),
    transcript: transcript,
  );
}

String _briefly(Object error) {
  final text = error.toString();
  return text.length > 300 ? '${text.substring(0, 300)}…' : text;
}
