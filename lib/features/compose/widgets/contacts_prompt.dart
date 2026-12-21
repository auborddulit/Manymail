// MailGyver - a fork of Manymail.
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import 'package:flutter/material.dart';

import '../../../kit/kit_colors.dart';
import '../../../l10n/app_localizations.dart';

/// The one-time offer to search the contacts too, shown while typing "To".
class ContactsPrompt extends StatelessWidget {
  const ContactsPrompt({
    required this.onLater,
    required this.onAllow,
    super.key,
  });

  final VoidCallback onLater;
  final VoidCallback onAllow;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final kit = KitColors.of(context);
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      decoration: BoxDecoration(
        color: kit.accentSoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.contactsPromptTitle,
            style: theme.textTheme.titleSmall?.copyWith(
              color: kit.onAccentSoft,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l.contactsPromptBody,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: kit.onAccentSoft,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(onPressed: onLater, child: Text(l.later)),
              const SizedBox(width: 4),
              FilledButton(onPressed: onAllow, child: Text(l.allow)),
            ],
          ),
        ],
      ),
    );
  }
}
