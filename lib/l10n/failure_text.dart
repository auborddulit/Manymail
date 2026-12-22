// MailGyver - a fork of Manymail.
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import '../smtp/smtp_failure.dart';
import 'app_localizations.dart';

/// A failure told in plain words: what happened, and what to do about it.
///
/// The server's own reply is shown next to it, unchanged: this text explains
/// it, it never replaces it.
class FailureText {
  const FailureText({required this.title, this.advice});

  final String title;
  final String? advice;
}

extension ExplainFailure on AppLocalizations {
  /// Picks the explanation that fits [failure].
  FailureText explain(SmtpFailure? failure) {
    if (failure == null) {
      return FailureText(title: failOtherTitle, advice: failOtherAdvice);
    }

    switch (failure.problem) {
      case SendProblem.noRecipients:
        return FailureText(title: failNoRecipientsTitle);
      case SendProblem.unsafeAddress:
        return FailureText(
          title: failUnsafeAddressTitle,
          advice: failUnsafeAddressAdvice(
            failure.rejectedAddress?.trim() ?? '',
          ),
        );
      case SendProblem.maybeDelivered:
        return FailureText(
          title: failMaybeSentTitle,
          advice: failMaybeSentAdvice,
        );
      case SendProblem.alreadySending:
        return FailureText(
          title: failAlreadySendingTitle,
          advice: failAlreadySendingAdvice,
        );
      case SendProblem.interrupted:
        return FailureText(
          title: failInterruptedTitle,
          advice: failMaybeSentAdvice,
        );
      case SendProblem.domainMissing:
        return FailureText(
          title: failDomainMissingTitle,
          advice: failDomainMissingAdvice,
        );
      case null:
        break;
    }

    if (failure.kind == SmtpFailureKind.network) {
      return FailureText(title: failNetworkTitle, advice: failNetworkAdvice);
    }
    if (failure.kind == SmtpFailureKind.tls) {
      return FailureText(title: failTlsTitle, advice: failTlsAdvice);
    }
    if (failure.kind == SmtpFailureKind.transient) {
      return FailureText(title: failBusyTitle, advice: failBusyAdvice);
    }
    if (failure.isSenderRejection) {
      return FailureText(
        title: failSenderTitle,
        advice: failSenderAdvice(failure.rejectedAddress?.trim() ?? ''),
      );
    }
    return switch (failure.stage) {
      SmtpStage.authenticate => FailureText(
        title: failLoginTitle,
        advice: failLoginAdvice,
      ),
      SmtpStage.recipient => FailureText(
        title: failRecipientsTitle,
        advice: failRecipientsAdvice,
      ),
      SmtpStage.data => FailureText(
        title: failMessageTitle,
        advice: failMessageAdvice,
      ),
      _ => FailureText(title: failOtherTitle, advice: failOtherAdvice),
    };
  }
}
