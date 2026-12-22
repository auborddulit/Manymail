// MailGyver - a fork of Manymail.
// Copyright (C) 2026 Bunny Pranav
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.


import 'package:flutter/material.dart';

import '../../kit/kit_colors.dart';

/// The round badge at the top of a sheet's ending.
enum SheetBadge { ok, wait, ko }

/// A centred ending: badge, title, a card of explanation, then the buttons.
class SheetEnding extends StatelessWidget {
  const SheetEnding({
    super.key,
    required this.badge,
    required this.title,
    required this.card,
    required this.primary,
    this.subtitle,
    this.secondary,
    this.details,
    this.link,
  });

  final SheetBadge badge;
  final String title;
  final String? subtitle;
  final List<Widget> card;
  final (String, VoidCallback) primary;
  final (String, VoidCallback)? secondary;
  final Widget? details;

  /// A quiet text button under the others, such as "Technical details".
  final (String, VoidCallback)? link;

  @override
  Widget build(BuildContext context) {
    final kit = KitColors.of(context);
    final theme = Theme.of(context);
    final (icon, background, foreground) = switch (badge) {
      SheetBadge.ok => (Icons.check, kit.accent, kit.onAccent),
      SheetBadge.wait => (Icons.hourglass_empty, kit.accentSoft, kit.onAccentSoft),
      SheetBadge.ko => (Icons.priority_high, kit.error, kit.onAccent),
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
        if (card.isNotEmpty) ...[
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
        ],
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
        if (link != null) ...[
          const SizedBox(height: 6),
          TextButton(onPressed: link!.$2, child: Text(link!.$1)),
        ],
        if (details != null) ...[const SizedBox(height: 12), details!],
      ],
    );
  }
}

/// The server's words, unchanged, in a fixed-width face.
class ServerQuote extends StatelessWidget {
  const ServerQuote(this.text, {super.key});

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
