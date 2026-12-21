// MailGyver - a fork of Manymail.
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import '../data/models/enums.dart';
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
