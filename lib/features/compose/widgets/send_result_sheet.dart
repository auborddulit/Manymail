// MailGyver - a fork of Manymail.
// Copyright (C) 2026 Bunny Pranav
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../data/models/outgoing_message.dart';
import '../../../kit/kit_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/failure_text.dart';
import '../../../l10n/labels.dart';
import '../../../smtp/send_service.dart';
import '../../common/protocol_widgets.dart';

/// What one send attempt gave: the server's verdict and the stored message.
typedef SendResult = ({SendOutcome outcome, OutgoingMessage message});

/// Runs one send attempt, reporting its steps.
typedef SendAttempt = Future<SendResult> Function(SendProgress onProgress);

/// Where the user wants to go once the sheet closes.
enum SendSheetChoice {
  /// Start a fresh mail.
  writeNew,

  /// Open the sent list.
  seeSent,

  /// Open "To send", where the mail waits.
  seeOutbox,

  /// Stay on the mail to change it.
  edit,
}

/// The three endings of a send, as the user sees them.
enum SendEnding {
  /// The server took it.
  sent,

  /// It could not leave yet and waits in "To send".
  waiting,

  /// The server, or the app, refused it: something has to change first.
  refused;

  static SendEnding of(SendOutcome outcome) {
    if (outcome.success) return SendEnding.sent;
    if (outcome.isRetryable) return SendEnding.waiting;
    return SendEnding.refused;
  }

  /// Where closing the sheet without a button leads.
  SendSheetChoice get defaultChoice => switch (this) {
    SendEnding.sent => SendSheetChoice.seeSent,
    SendEnding.waiting => SendSheetChoice.seeOutbox,
    SendEnding.refused => SendSheetChoice.edit,
  };
}

/// Sends with [attempt] while showing each step, then shows how it ended.
///
/// [onSettled] runs after every attempt, so the caller keeps its copy of the
/// message in step, including after "Try again now".
Future<SendSheetChoice> showSendSheet({
  required BuildContext context,
  required SendAttempt attempt,
  required ValueChanged<SendResult> onSettled,
  String? host,
}) async {
  final choice = await showModalBottomSheet<SendSheetChoice>(
    context: context,
    isScrollControlled: true,
    isDismissible: false,
    enableDrag: false,
    builder: (context) => SendSheet(
      attempt: attempt,
      onSettled: onSettled,
      host: host,
    ),
  );
  return choice ?? SendSheetChoice.edit;
}

class SendSheet extends StatefulWidget {
  const SendSheet({
    required this.attempt,
    required this.onSettled,
    this.host,
    super.key,
  });

  final SendAttempt attempt;
  final ValueChanged<SendResult> onSettled;
  final String? host;

  @override
  State<SendSheet> createState() => _SendSheetState();
}

class _SendSheetState extends State<SendSheet> {
  final _step = ValueNotifier<SendStep>(SendStep.connecting);
  SendResult? _result;
  bool _showDetails = false;

  @override
  void initState() {
    super.initState();
    _run();
  }

  @override
  void dispose() {
    _step.dispose();
    super.dispose();
  }

  void _retry() {
    setState(() {
      _result = null;
      _showDetails = false;
      _step.value = SendStep.connecting;
    });
    _run();
  }

  Future<void> _run() async {
    final result = await widget.attempt((step) => _step.value = step);
    widget.onSettled(result);
    if (mounted) setState(() => _result = result);
  }

  void _close(SendSheetChoice choice) => Navigator.of(context).pop(choice);

  @override
  Widget build(BuildContext context) {
    final result = _result;
    return PopScope(
      // Not while it is leaving; afterwards, back goes where the ending leads.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || result == null) return;
        _close(SendEnding.of(result.outcome).defaultChoice);
      },
      child: SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.9,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: AnimatedSize(
              duration: const Duration(milliseconds: 200),
              alignment: Alignment.topCenter,
              child: result == null
                  ? _Progress(step: _step, host: widget.host)
                  : _ending(context, result),
            ),
          ),
        ),
      ),
    );
  }

  Widget _ending(BuildContext context, SendResult result) {
    final l = AppLocalizations.of(context);
    final outcome = result.outcome;
    final details = _showDetails
        ? TranscriptView(text: outcome.transcript)
        : null;

    switch (SendEnding.of(outcome)) {
      case SendEnding.sent:
        return _Ending(
          badge: _Badge.ok,
          title: l.sentTitle,
          subtitle: l.recipients(result.message),
          card: [
            Text(l.sentBody),
            const SizedBox(height: 6),
            Text(l.sentListNote),
            if (outcome.rejectedRecipients.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(l.sentPartial(outcome.rejectedRecipients.length)),
              for (final rejected in outcome.rejectedRecipients)
                _Quote('${rejected.address}\n${rejected.response}'),
            ],
          ],
          primary: (l.writeNewMail, () => _close(SendSheetChoice.writeNew)),
          secondary: (l.seeInSent, () => _close(SendSheetChoice.seeSent)),
        );

      case SendEnding.waiting:
        final failure = outcome.failure;
        final reply = failure?.serverResponse;
        return _Ending(
          badge: _Badge.wait,
          title: l.notYetTitle,
          subtitle: l.explain(failure).title,
          card: [
            Text(
              result.message.nextRetryAt == null
                  ? l.notYetStopped
                  : l.notYetBody,
            ),
            if (reply != null && reply.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(l.serverAnswered),
              _Quote(reply),
            ],
          ],
          primary: (l.ok, () => _close(SendSheetChoice.seeOutbox)),
          secondary: (l.retryNow, _retry),
        );

      case SendEnding.refused:
        final failure = outcome.failure;
        final text = l.explain(failure);
        final reply = failure?.serverResponse;
        return _Ending(
          badge: _Badge.ko,
          title: text.title,
          card: [
            if (reply != null && reply.isNotEmpty) ...[
              Text(l.serverAnswered),
              _Quote(reply),
              const SizedBox(height: 8),
            ],
            if (text.advice != null) Text(text.advice!),
          ],
          primary: (l.editMail, () => _close(SendSheetChoice.edit)),
          secondary: outcome.transcript.isEmpty
              ? null
              : (
                  _showDetails ? l.hideDetails : l.technicalDetails,
                  () => setState(() => _showDetails = !_showDetails),
                ),
          details: details,
        );
    }
  }
}

/// The steps while the mail is leaving.
class _Progress extends StatelessWidget {
  const _Progress({required this.step, required this.host});

  final ValueListenable<SendStep> step;
  final String? host;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final kit = KitColors.of(context);
    final theme = Theme.of(context);
    final labels = {
      SendStep.connecting: host == null ? l.stepConnecting : l.stepConnectingTo(host!),
      SendStep.identifying: l.stepIdentifying,
      SendStep.sending: l.stepSending,
      SendStep.awaitingReply: l.stepAwaitingReply,
    };

    return ValueListenableBuilder<SendStep>(
      valueListenable: step,
      builder: (context, current, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.sheetSendingTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: 16),
          for (final s in SendStep.values)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(
                children: [
                  SizedBox.square(
                    dimension: 22,
                    child: s.index < current.index
                        ? Icon(Icons.check, size: 20, color: kit.accent)
                        : s == current
                        ? Padding(
                            padding: const EdgeInsets.all(2),
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: kit.accent,
                            ),
                          )
                        : Icon(
                            Icons.circle_outlined,
                            size: 18,
                            color: kit.textMuted,
                          ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      s == current ? '${labels[s]}…' : labels[s]!,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: s.index > current.index
                            ? kit.textMuted
                            : kit.text,
                        fontWeight: s == current ? FontWeight.w600 : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 14),
          Text(
            l.sheetCanLeave,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: kit.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

enum _Badge { ok, wait, ko }

/// A centred ending: badge, title, a card of explanation, then the buttons.
class _Ending extends StatelessWidget {
  const _Ending({
    required this.badge,
    required this.title,
    required this.card,
    required this.primary,
    this.subtitle,
    this.secondary,
    this.details,
  });

  final _Badge badge;
  final String title;
  final String? subtitle;
  final List<Widget> card;
  final (String, VoidCallback) primary;
  final (String, VoidCallback)? secondary;
  final Widget? details;

  @override
  Widget build(BuildContext context) {
    final kit = KitColors.of(context);
    final theme = Theme.of(context);
    final (icon, background, foreground) = switch (badge) {
      _Badge.ok => (Icons.check, kit.accent, kit.onAccent),
      _Badge.wait => (Icons.hourglass_empty, kit.accentSoft, kit.onAccentSoft),
      _Badge.ko => (Icons.priority_high, kit.error, kit.onAccent),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: background,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: foreground, size: 30),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          title,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge,
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle!,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: kit.textSecondary,
            ),
          ),
        ],
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: kit.card,
            borderRadius: BorderRadius.circular(16),
          ),
          child: DefaultTextStyle.merge(
            style: theme.textTheme.bodyMedium?.copyWith(
              color: kit.textSecondary,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: card,
            ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 56,
          child: FilledButton(onPressed: primary.$2, child: Text(primary.$1)),
        ),
        if (secondary != null) ...[
          const SizedBox(height: 10),
          SizedBox(
            height: 52,
            child: OutlinedButton(
              onPressed: secondary!.$2,
              child: Text(secondary!.$1),
            ),
          ),
        ],
        if (details != null) ...[const SizedBox(height: 12), details!],
      ],
    );
  }
}

/// The server's words, unchanged, in a fixed-width face.
class _Quote extends StatelessWidget {
  const _Quote(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final kit = KitColors.of(context);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: kit.background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: SelectableText(
        text,
        style: TextStyle(fontFamily: 'monospace', fontSize: 13, color: kit.text),
      ),
    );
  }
}
