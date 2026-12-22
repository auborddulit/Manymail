// MailGyver - a fork of Manymail.
// Copyright (C) 2026 Bunny Pranav
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.


import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/mail_domain.dart';
import '../../kit/kit_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../routing/app_router.dart';

/// The choices on one domain, in a sheet that rises from the bottom.
/// "Delete" comes last, in red.
Future<void> showDomainActions(
  BuildContext context,
  WidgetRef ref,
  MailDomain domain,
) async {
  final l = AppLocalizations.of(context);
  final action = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (context) {
      final kit = KitColors.of(context);
      final theme = Theme.of(context);
      Widget item(String value, IconData icon, String label, {bool danger = false}) =>
          ListTile(
            leading: Icon(icon, color: danger ? kit.error : kit.textSecondary),
            title: Text(
              label,
              style: danger ? TextStyle(color: kit.error) : null,
            ),
            onTap: () => Navigator.of(context).pop(value),
          );
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(domain.label, style: theme.textTheme.titleLarge),
                    Text(
                      '@${domain.domain}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: kit.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              item('edit', Icons.edit_outlined, l.edit),
              item('presets', Icons.badge_outlined, l.identities),
              item('duplicate', Icons.content_copy, l.duplicate),
              if (!domain.isDefault)
                item('default', Icons.star_outline, l.makeDefault),
              const Divider(indent: 16, endIndent: 16),
              item('delete', Icons.delete_outline, l.delete, danger: true),
            ],
          ),
        ),
      );
    },
  );
  if (action == null || !context.mounted) return;

  final repository = ref.read(domainRepositoryProvider);
  switch (action) {
    case 'edit':
      unawaited(context.push(Routes.editDomain(domain.id)));
    case 'presets':
      unawaited(context.push(Routes.presets(domain.id)));
    case 'duplicate':
      await repository.duplicate(domain.id, copyName: l.copyName);
    case 'default':
      await repository.setDefault(domain.id);
    case 'delete':
      await confirmDeleteDomain(context, ref, domain);
  }
}

/// Deleting a domain cannot be undone and orphans anything that referenced
/// it, so say how much is at stake before asking. True once deleted.
Future<bool> confirmDeleteDomain(
  BuildContext context,
  WidgetRef ref,
  MailDomain domain,
) async {
  final repository = ref.read(domainRepositoryProvider);
  final referencing = await repository.referencingMessageCount(domain.id);
  if (!context.mounted) return false;
  final l = AppLocalizations.of(context);

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l.deleteDomainTitle(domain.label)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.deleteDomainBody),
          if (referencing > 0) ...[
            const SizedBox(height: 12),
            Text(l.deleteDomainUsed(referencing)),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l.delete),
        ),
      ],
    ),
  );

  if (!(confirmed ?? false)) return false;
  await repository.delete(domain.id);
  return true;
}
