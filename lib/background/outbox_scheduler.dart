// MailGyver - a fork of Manymail.
// Copyright (C) 2026 Bunny Pranav
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import 'package:workmanager/workmanager.dart';

import '../data/models/outgoing_message.dart';
import '../data/repositories/message_repository.dart';
import 'outbox_worker.dart';

/// Schedules the background outbox run.
///
/// There is deliberately **one** source of truth for when a message is tried
/// again: the `nextRetryAt` column. WorkManager is asked to wake us at the
/// earliest of those times and nothing more, so its own backoff and ours can
/// never disagree about the schedule.
class OutboxScheduler {
  const OutboxScheduler();

  /// Unique name, so re-scheduling replaces the pending run rather than
  /// stacking up a queue of duplicate wake-ups.
  static const String uniqueName = 'manymail.outbox';

  /// Registered once at startup so the retry callback exists.
  static Future<void> initialize() =>
      Workmanager().initialize(callbackDispatcher);

  /// Asks WorkManager to run the outbox after [delay], once there is a network.
  ///
  /// From the app, the newest computed time replaces the pending run. From
  /// inside a running outbox task ([fromRunningTask]), the new run is chained
  /// after the current one instead: replacing it would cancel the very task
  /// that is asking.
  Future<void> scheduleIn(
    Duration delay, {
    bool fromRunningTask = false,
  }) => Workmanager().registerOneOffTask(
    uniqueName,
    outboxTaskName,
    initialDelay: delay.isNegative ? Duration.zero : delay,
    // No point waking without a network — this work is nothing but network.
    constraints: Constraints(networkType: NetworkType.connected),
    // `update` maps to APPEND_OR_REPLACE on Android.
    existingWorkPolicy: fromRunningTask
        ? ExistingWorkPolicy.update
        : ExistingWorkPolicy.replace,
    // Applies only if the task itself fails to complete, not to message retry.
    backoffPolicy: BackoffPolicy.exponential,
    backoffPolicyDelay: const Duration(minutes: 1),
  );

  /// Works out when the next attempt is due and schedules for then.
  ///
  /// Cancels the pending run when nothing is waiting, so an empty outbox does
  /// not keep waking the device.
  Future<void> scheduleNextFrom(
    MessageRepository messages, {
    bool fromRunningTask = false,
  }) async {
    final outbox = await messages.watchOutbox().first;
    final waiting = outbox
        .where((m) => m.status == MessageStatus.queued)
        .toList();

    if (waiting.isEmpty) {
      // A running task finishes on its own; cancelling would stop it.
      if (!fromRunningTask) await cancel();
      return;
    }

    final now = DateTime.now();
    DateTime? earliest;
    for (final message in waiting) {
      // A queued message with no time set is due immediately.
      final at = message.nextRetryAt ?? now;
      if (earliest == null || at.isBefore(earliest)) earliest = at;
    }

    if (earliest == null) {
      if (!fromRunningTask) await cancel();
      return;
    }
    await scheduleIn(
      earliest.difference(now),
      fromRunningTask: fromRunningTask,
    );
  }

  Future<void> cancel() => Workmanager().cancelByUniqueName(uniqueName);
}
