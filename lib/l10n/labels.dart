// MailGyver - a fork of Manymail.
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import '../core/header_policy.dart';
import '../core/validation/rfc5322.dart';
import '../data/models/outgoing_message.dart';
import '../smtp/smtp_failure.dart';
import 'app_localizations.dart';

/// The names of the app's choices in the user's language. The enums keep
/// their English `label` for logs and transcripts only.
extension LocalizedLabels on AppLocalizations {
  String security(SmtpSecurity value) => switch (value) {
    SmtpSecurity.none => securityNone,
    SmtpSecurity.starttls => 'STARTTLS',
    SmtpSecurity.implicitTls => securityImplicitTls,
  };

  String authMode(SmtpAuthMode value) => switch (value) {
    SmtpAuthMode.auto => authAuto,
    SmtpAuthMode.none => authNone,
    SmtpAuthMode.plain => 'PLAIN',
    SmtpAuthMode.login => 'LOGIN',
    SmtpAuthMode.cramMd5 => 'CRAM-MD5',
  };

  String status(MessageStatus value) => switch (value) {
    MessageStatus.draft => statusDraft,
    MessageStatus.queued => statusQueued,
    MessageStatus.sending => statusSending,
    MessageStatus.sent => statusSent,
    MessageStatus.failed => statusFailed,
  };

  String stage(SmtpStage value) => switch (value) {
    SmtpStage.connect => stageConnect,
    SmtpStage.greeting => stageGreeting,
    SmtpStage.ehlo => 'EHLO',
    SmtpStage.startTls => 'STARTTLS',
    SmtpStage.authenticate => stageAuthenticate,
    SmtpStage.envelopeSender => stageSender,
    SmtpStage.recipient => stageRecipient,
    SmtpStage.data => stageData,
    SmtpStage.quit => stageQuit,
  };
}

/// Sizes, addresses and headers, said in the user's language.
extension LocalizedMessages on AppLocalizations {
  /// "12 KB", "1.5 MB"; in French "12 Ko", "1,5 Mo".
  String size(int bytes) {
    if (bytes < 1024) return sizeBytes(bytes);
    var value = bytes / 1024;
    var unit = 0;
    while (value >= 1024 && unit < 2) {
      value /= 1024;
      unit++;
    }
    var number = value >= 10
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(1);
    if (localeName.startsWith('fr')) number = number.replaceAll('.', ',');
    return switch (unit) {
      0 => sizeKb(number),
      1 => sizeMb(number),
      _ => sizeGb(number),
    };
  }

  /// What is wrong with the part before the @, or null when it is fine.
  String? localPartHint(LocalPartResult result) => switch (result.issue) {
    LocalPartIssue.none => null,
    LocalPartIssue.empty => aliasEmpty,
    LocalPartIssue.tooLong => aliasTooLong(maxLocalPartLength),
    LocalPartIssue.leadingDot => aliasLeadingDot,
    LocalPartIssue.trailingDot => aliasTrailingDot,
    LocalPartIssue.consecutiveDots => aliasDoubleDot,
    LocalPartIssue.illegalCharacter => aliasBadCharacter(
      result.offendingCharacter ?? '?',
    ),
  };

  /// Why a custom header cannot be used as typed, or null when it can.
  String? headerProblem(String name, HeaderVerdict verdict) =>
      switch (verdict) {
        HeaderVerdict.allowed => null,
        HeaderVerdict.malformed => headerMalformed,
        HeaderVerdict.reserved => headerReserved(name.trim()),
        HeaderVerdict.duplicated => headerDuplicated(name.trim()),
      };
}

/// How a mail and its timing read in lists.
extension LocalizedLists on AppLocalizations {
  /// "camille@exemple.fr", or "camille@exemple.fr +2".
  String recipients(OutgoingMessage message) {
    final all = message.allRecipients;
    if (all.isEmpty) return noRecipients;
    if (all.length == 1) return toRecipient(all.first);
    return toRecipients(all.first, all.length - 1);
  }

  String subjectOrPlaceholder(OutgoingMessage message) =>
      message.subject.isEmpty ? noSubject : message.subject;

  /// "30 s", "5 min", "2 h".
  String delay(Duration delay) {
    if (delay.inMinutes < 1) return delaySeconds(delay.inSeconds);
    if (delay.inHours < 1) return delayMinutes(delay.inMinutes);
    return delayHours(delay.inHours);
  }
}
