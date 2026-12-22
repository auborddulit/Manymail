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

import '../../core/validation/rfc5322.dart';
import '../../data/models/mail_domain.dart';
import '../../kit/kit_widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';

/// Creates or edits one saved identity.
class PresetEditorScreen extends ConsumerStatefulWidget {
  const PresetEditorScreen({required this.domainId, this.presetId, super.key});

  final int domainId;

  /// Null when creating.
  final int? presetId;

  @override
  ConsumerState<PresetEditorScreen> createState() => _PresetEditorScreenState();
}

class _PresetEditorScreenState extends ConsumerState<PresetEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _localPart = TextEditingController();
  final _displayName = TextEditingController();
  final _replyTo = TextEditingController();
  final _signature = TextEditingController();

  IdentityPreset? _existing;
  bool _loading = true;

  bool get _isNew => widget.presetId == null;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_isNew) {
      setState(() => _loading = false);
      return;
    }
    final presets = await ref
        .read(domainRepositoryProvider)
        .getPresets(widget.domainId);
    final preset = presets.where((p) => p.id == widget.presetId).firstOrNull;
    if (!mounted) return;
    setState(() {
      _existing = preset;
      if (preset != null) {
        _name.text = preset.name;
        _localPart.text = preset.localPart;
        _displayName.text = preset.displayName;
        _replyTo.text = preset.replyTo ?? '';
        _signature.text = preset.signature ?? '';
      }
      _loading = false;
    });
  }

  @override
  void dispose() {
    for (final c in [_name, _localPart, _displayName, _replyTo, _signature]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final repository = ref.read(domainRepositoryProvider);
    final replyTo = _replyTo.text.trim();
    final signature = _signature.text.trim();

    if (_isNew) {
      await repository.createPreset(
        widget.domainId,
        name: _name.text.trim(),
        localPart: _localPart.text.trim(),
        displayName: _displayName.text.trim(),
        replyTo: replyTo.isEmpty ? null : replyTo,
        signature: signature.isEmpty ? null : signature,
      );
    } else if (_existing != null) {
      await repository.updatePreset(
        _existing!.copyWith(
          name: _name.text.trim(),
          localPart: _localPart.text.trim(),
          displayName: _displayName.text.trim(),
          replyTo: replyTo.isEmpty ? null : replyTo,
          signature: signature.isEmpty ? null : signature,
        ),
      );
    }
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final domains =
        ref.watch(domainsProvider).value ?? const <MailDomain>[];
    final domain =
        domains.where((MailDomain d) => d.id == widget.domainId).firstOrNull;
    final preview = domain == null
        ? null
        : formatMailbox(
            displayName: _displayName.text,
            localPart: _localPart.text,
            domain: domain.domain,
          );

    final l = AppLocalizations.of(context);
    // Width left for the screen's fields, less their padding and some room
    // to type the alias.
    final room = MediaQuery.sizeOf(context).width - 32 - 28 - 90;
    final suffixBelow =
        domain != null &&
        kitTextWidth(
              context,
              '@${domain.domain}',
              Theme.of(context).textTheme.bodyLarge,
            ) >
            room;
    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? l.identityNew : l.identityEdit),
        actions: [
          TextButton(onPressed: _save, child: Text(l.save)),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              decoration: InputDecoration(
                labelText: l.identityName,
                helperText: l.identityNameHelp,
                helperMaxLines: 3,
              ),
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? l.identityNameMissing : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _localPart,
              decoration: InputDecoration(
                labelText: l.alias,
                // Inside the field while it leaves room to type, under it
                // otherwise (a long domain, a large text).
                suffixText: domain == null || suffixBelow
                    ? null
                    : '@${domain.domain}',
                helperText: domain != null && suffixBelow
                    ? '@${domain.domain}'
                    : null,
                helperMaxLines: 2,
              ),
              autocorrect: false,
              onChanged: (_) => setState(() {}),
              validator: (v) {
                if ((v ?? '').trim().isEmpty) return l.aliasMissing;
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _displayName,
              decoration: InputDecoration(labelText: l.displayName),
              onChanged: (_) => setState(() {}),
            ),
            if (preview != null) ...[
              const SizedBox(height: 12),
              _Preview(text: preview),
            ],
            const SizedBox(height: 12),
            TextFormField(
              controller: _replyTo,
              decoration: InputDecoration(labelText: l.replyToOptional),
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _signature,
              decoration: InputDecoration(
                labelText: l.signatureOverride,
                helperText: l.signatureOverrideHelp,
                helperMaxLines: 4,
              ),
              maxLines: 4,
            ),
          ],
        ),
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context).fromPreview,
            style: Theme.of(context).textTheme.labelSmall,
          ),
          const SizedBox(height: 4),
          SelectableText(
            text,
            style: const TextStyle(fontFamily: 'monospace'),
          ),
        ],
      ),
    );
  }
}
