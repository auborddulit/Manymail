// MailGyver - a fork of Manymail.
// Copyright (C) 2026 Bunny Pranav
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../background/retry_policy.dart';
import '../../data/models/outgoing_message.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/failure_text.dart';
import '../../l10n/labels.dart';
import '../../providers.dart';
import '../../routing/app_router.dart';
import '../../smtp/smtp_failure.dart';
import '../common/protocol_widgets.dart';

/// Messages waiting to go out, and messages the server refused.
///
/// A send that fails for a retryable reason — no network, a timeout, a 4xx —
/// lands here as `queued` rather than being lost. A 5xx refusal lands here as
/// `failed` and is not retried, because retrying would never help.
class OutboxScreen extends ConsumerWidget {
  const OutboxScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final outbox = ref.watch(outboxProvider);
    final l = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l.tabOutbox)),
      body: outbox.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(l.loadFailed)),
        data: (items) => items.isEmpty
            ? const _Empty()
            : ListView.separated(
                itemCount: items.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) =>
                    _OutboxTile(message: items[index]),
              ),
      ),
    );
  }
}

class _OutboxTile extends ConsumerStatefulWidget {
  const _OutboxTile({required this.message});

  final OutgoingMessage message;

  @override
  ConsumerState<_OutboxTile> createState() => _OutboxTileState();
}

class _OutboxTileState extends ConsumerState<_OutboxTile> {
  bool _retrying = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final message = widget.message;
    final failed = message.status == MessageStatus.failed;
    final l = AppLocalizations.of(context);

    return ExpansionTile(
      leading: Icon(
        failed ? Icons.error_outline : Icons.schedule,
        color: failed ? theme.colorScheme.error : null,
      ),
      title: Text(
        l.subjectOrPlaceholder(message),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            message.fromHeader,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.primary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            [
              l.status(message.status),
              l.recipients(message),
              if (message.retryCount > 0) l.attempts(message.retryCount),
            ].join(' · '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (_nextAttemptLabel(l, message) case final label?)
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
        ],
      ),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // What went wrong, in the user's language, when this version
              // stored its kind. Older rows fall back to the stored text.
              if (SmtpFailure.fromFailureCode(
                    message.failureCode,
                    serverResponse: message.lastResponseLine,
                  )
                  case final failure?) ...[
                ResultBanner(
                  icon: failure.isRetryable
                      ? Icons.schedule
                      : Icons.error_outline,
                  tone: failed ? ResultTone.error : ResultTone.warning,
                  title: l.explain(failure).title,
                  body: l.explain(failure).advice ?? l.lastAttemptFailed,
                ),
                if (message.lastResponseLine != null)
                  ResultBanner(
                    icon: Icons.dns_outlined,
                    tone: ResultTone.info,
                    title: l.serverSaid,
                    body: message.lastResponseLine!,
                    monospaceBody: true,
                  ),
              ] else if (message.lastResponseLine != null)
                ResultBanner(
                  icon: Icons.dns_outlined,
                  tone: failed ? ResultTone.error : ResultTone.warning,
                  title: l.serverSaid,
                  body: message.lastResponseLine!,
                  monospaceBody: true,
                )
              else if (message.lastError != null)
                ResultBanner(
                  icon: Icons.wifi_off,
                  tone: ResultTone.warning,
                  title: l.lastAttemptFailed,
                  body: message.lastError!,
                ),

              if (message.transcript != null)
                TranscriptExpander(transcript: message.transcript!),

              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => context.go(Routes.editDraft(message.id!)),
                      icon: const Icon(Icons.edit_outlined),
                      label: Text(l.edit),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _retrying ? null : _retry,
                      icon: _retrying
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.refresh),
                      label: Text(_retrying ? l.sending : l.retryNow),
                    ),
                  ),
                ],
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _cancel,
                  icon: const Icon(Icons.close),
                  label: Text(l.backToDrafts),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// When the background worker will try this one again, in words.
  String? _nextAttemptLabel(AppLocalizations l, OutgoingMessage message) {
    if (message.status != MessageStatus.queued) return null;
    final at = message.nextRetryAt;
    if (at == null) {
      return message.retryCount >= RetryPolicy.maxAttempts
          ? l.retryStopped
          : l.willSendWhenOnline;
    }
    final wait = at.difference(DateTime.now());
    if (wait.isNegative) return l.dueNow;
    return l.nextAttemptIn(l.delay(wait));
  }

  /// Sends through the same coordinator the composer uses, so a retry behaves
  /// identically to an original send.
  Future<void> _retry() async {
    setState(() => _retrying = true);
    final result = await ref
        .read(sendCoordinatorProvider)
        .send(widget.message);
    if (!mounted) return;
    setState(() => _retrying = false);
    final l = AppLocalizations.of(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.outcome.success
              ? l.sentBanner
              : '${l.stillFailing} · ${l.explain(result.outcome.failure).title}',
        ),
      ),
    );
  }

  /// Puts the message back in drafts so it can be fixed rather than retried
  /// blindly.
  Future<void> _cancel() async {
    await ref.read(messageRepositoryProvider).save(
      widget.message.copyWith(
        status: MessageStatus.draft,
        updatedAt: DateTime.now(),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.outbox_outlined, size: 56),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context).noOutboxTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context).noOutboxBody,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}
