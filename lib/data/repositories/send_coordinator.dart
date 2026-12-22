// MailGyver - a fork of Manymail.
// Copyright (C) 2026 Bunny Pranav
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import 'dart:math';

import '../../background/outbox_scheduler.dart';
import '../../smtp/send_service.dart';
import '../../smtp/smtp_failure.dart';
import '../models/outgoing_message.dart';
import '../outbox_transition.dart';
import 'attachment_repository.dart';
import 'domain_repository.dart';
import 'message_repository.dart';

/// Ties together the pieces a send needs: the message record, the domain, the
/// stored credential, and the status transitions afterwards.
///
/// Both the composer and the outbox go through here, so a message sent from
/// either place follows exactly the same path and ends in the same state.
class SendCoordinator {
  const SendCoordinator({
    required this.messages,
    required this.domains,
    required this.sender,
    required this.attachments,
    this.scheduler = const OutboxScheduler(),
  });

  final MessageRepository messages;
  final DomainRepository domains;
  final SendService sender;
  final AttachmentRepository attachments;

  /// Books the background wake-up for anything left queued. Injectable so
  /// tests do not touch the platform.
  final OutboxScheduler scheduler;

  /// Attempts one send and records the result.
  ///
  /// Returns the outcome alongside the stored message, whose status is now
  /// `sent`, `queued` (retryable failure) or `failed` (refused).
  ///
  /// Set [reschedule] to false when the caller books the next wake-up itself
  /// once it is done, as the background worker does.
  Future<({SendOutcome outcome, OutgoingMessage message})> send(
    OutgoingMessage message, {
    bool reschedule = true,
    SendProgress? onProgress,
  }) async {
    final domain = await domains.getById(message.domainId ?? -1);

    if (domain == null) {
      final failed = message.copyWith(
        status: MessageStatus.failed,
        updatedAt: DateTime.now(),
        lastError:
            'The domain this message was written for no longer exists. '
            'Open it and choose another domain.',
        failureCode: _domainMissing.failureCode,
      );
      final id = await messages.save(failed);
      return (
        outcome: SendOutcome(
          success: false,
          transcript: '',
          failure: _domainMissing,
        ),
        message: failed.copyWith(id: id),
      );
    }

    // Claim the message first: this both marks it in flight, so an interrupted
    // send leaves a recoverable record, and stops a second sender from
    // picking it up at the same time.
    final id = await messages.claimForSending(message);
    if (id == null) {
      final current = message.id == null
          ? null
          : await messages.getById(message.id!);
      return (
        outcome: SendOutcome(
          success: false,
          transcript: '',
          failure: _alreadyClaimed(),
        ),
        message: current ?? message,
      );
    }
    final inFlight = message.copyWith(id: id, status: MessageStatus.sending);

    final password = await domains.passwordFor(domain);
    final outcome = await sender.send(
      message: inFlight,
      domain: domain,
      password: password,
      attachments: await attachments.forMessage(id),
      onProgress: onProgress,
    );

    final settled = OutboxTransition.apply(
      inFlight,
      outcome,
      now: DateTime.now(),
      jitter: Random(),
    );

    await messages.save(settled);

    // Keep the background schedule in step with what is actually waiting.
    // Scheduling is best-effort: on a platform without WorkManager, or when
    // the OS refuses, the message still sits in the outbox for a manual retry.
    if (!reschedule) return (outcome: outcome, message: settled);
    try {
      await scheduler.scheduleNextFrom(messages);
    } catch (_) {
      // Ignored deliberately — see above.
    }

    return (outcome: outcome, message: settled);
  }

  /// Why a send could not start: the message's domain was deleted.
  static final SmtpFailure _domainMissing = SmtpFailure(
    kind: SmtpFailureKind.permanent,
    stage: SmtpStage.connect,
    summary: 'The domain of this message no longer exists.',
    problem: SendProblem.domainMissing,
  );

  /// Why a send was skipped: another sender holds the message.
  static SmtpFailure _alreadyClaimed() => SmtpFailure(
    kind: SmtpFailureKind.unknown,
    stage: SmtpStage.connect,
    summary: 'This message is already being sent, or has changed meanwhile.',
    problem: SendProblem.alreadySending,
  );
}
