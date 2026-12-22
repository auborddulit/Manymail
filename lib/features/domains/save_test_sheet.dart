// MailGyver - a fork of Manymail.
// Copyright (C) 2026 Bunny Pranav
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.


import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/enums.dart';
import '../../kit/kit_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/failure_text.dart';
import '../../providers.dart';
import '../../smtp/connection_tester.dart';
import '../../smtp/smtp_config.dart';
import '../../smtp/smtp_failure.dart';
import '../common/protocol_widgets.dart';
import '../common/sheet_ending.dart';

/// How the "Save and test" sheet was closed.
enum SaveTestChoice {
  /// The domain is saved: leave the editor.
  saved,

  /// Nothing was saved: back to the form to correct it.
  fix,
}

/// Tests [config] step by step, then calls [save] if the connection works.
///
/// When it does not, nothing is saved unless the user taps "Save anyway",
/// for a server that is only down for now. No mail is ever sent.
Future<SaveTestChoice> showSaveAndTestSheet({
  required BuildContext context,
  required SmtpConfig config,
  required Future<void> Function() save,
  String? password,
}) async {
  final choice = await showModalBottomSheet<SaveTestChoice>(
    context: context,
    isScrollControlled: true,
    isDismissible: false,
    enableDrag: false,
    builder: (context) =>
        SaveTestSheet(config: config, password: password, save: save),
  );
  return choice ?? SaveTestChoice.fix;
}

/// The steps a test goes through for [config], in order.
List<SmtpStage> expectedTestStages(SmtpConfig config) => [
  SmtpStage.connect,
  SmtpStage.greeting,
  if (config.security == SmtpSecurity.starttls) SmtpStage.startTls,
  if (config.authMode != SmtpAuthMode.none) SmtpStage.authenticate,
];

class SaveTestSheet extends ConsumerStatefulWidget {
  const SaveTestSheet({
    required this.config,
    required this.save,
    this.password,
    super.key,
  });

  final SmtpConfig config;
  final String? password;
  final Future<void> Function() save;

  @override
  ConsumerState<SaveTestSheet> createState() => _SaveTestSheetState();
}

class _SaveTestSheetState extends ConsumerState<SaveTestSheet> {
  final Set<SmtpStage> _passed = {};
  ConnectionTestReport? _report;
  bool _saving = false;
  bool _showDetails = false;

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    final report = await ref
        .read(connectionTesterProvider)
        .test(
          widget.config,
          password: widget.password,
          onStep: (step) {
            if (mounted && step.ok) setState(() => _passed.add(step.stage));
          },
        );
    if (report.success) await widget.save();
    if (mounted) setState(() => _report = report);
  }

  Future<void> _saveAnyway() async {
    if (_saving) return;
    setState(() => _saving = true);
    await widget.save();
    if (mounted) Navigator.of(context).pop(SaveTestChoice.saved);
  }

  void _close(SaveTestChoice choice) => Navigator.of(context).pop(choice);

  @override
  Widget build(BuildContext context) {
    final report = _report;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || report == null || _saving) return;
        _close(report.success ? SaveTestChoice.saved : SaveTestChoice.fix);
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
              child: report == null
                  ? _Progress(config: widget.config, passed: _passed)
                  : _ending(context, report),
            ),
          ),
        ),
      ),
    );
  }

  Widget _ending(BuildContext context, ConnectionTestReport report) {
    final l = AppLocalizations.of(context);
    final details = _showDetails
        ? TranscriptView(text: report.transcript)
        : null;
    final link = report.transcript.isEmpty
        ? null
        : (
            _showDetails ? l.hideDetails : l.technicalDetails,
            () => setState(() => _showDetails = !_showDetails),
          );

    if (report.success) {
      return SheetEnding(
        badge: SheetBadge.ok,
        title: l.domainSavedTitle,
        subtitle: l.domainSavedBody,
        card: [
          if (report.cleartextCredentialWarning) ...[
            Text(l.cleartextSentTitle),
            const SizedBox(height: 4),
            Text(l.cleartextSentBody),
          ],
        ],
        primary: (l.finished, () => _close(SaveTestChoice.saved)),
        link: link,
        details: details,
      );
    }

    final failure = report.failure;
    final text = l.explain(failure);
    final reply = failure?.serverResponse;
    return SheetEnding(
      badge: SheetBadge.ko,
      title: text.title,
      subtitle: l.domainNotSavedYet,
      card: [
        if (reply != null && reply.isNotEmpty) ...[
          Text(l.serverAnswered),
          ServerQuote(reply),
          const SizedBox(height: 8),
        ],
        if (text.advice != null) Text(text.advice!),
      ],
      primary: (l.fixSettings, () => _close(SaveTestChoice.fix)),
      secondary: (l.saveAnyway, _saveAnyway),
      link: link,
      details: details,
    );
  }
}

/// The steps while the server is being tried.
class _Progress extends StatelessWidget {
  const _Progress({required this.config, required this.passed});

  final SmtpConfig config;
  final Set<SmtpStage> passed;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final kit = KitColors.of(context);
    final theme = Theme.of(context);
    final stages = expectedTestStages(config);
    final current = stages.where((s) => !passed.contains(s)).firstOrNull;
    String label(SmtpStage s) => switch (s) {
      SmtpStage.connect => l.stepConnectServer,
      SmtpStage.startTls => l.stepEncrypting,
      SmtpStage.authenticate => l.stageAuthenticate,
      _ => l.stageGreeting,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.testingTitle, style: theme.textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(
          '${config.host}:${config.port}',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: kit.textSecondary,
          ),
        ),
        const SizedBox(height: 12),
        for (final s in stages)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Row(
              children: [
                SizedBox.square(
                  dimension: 22,
                  child: passed.contains(s)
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
                    s == current ? '${label(s)}…' : label(s),
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: passed.contains(s) || s == current
                          ? kit.text
                          : kit.textMuted,
                      fontWeight: s == current ? FontWeight.w600 : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 14),
        Text(
          l.testNoMail,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: kit.textSecondary,
          ),
        ),
      ],
    );
  }
}
