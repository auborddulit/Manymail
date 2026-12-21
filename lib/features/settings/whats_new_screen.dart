// MailGyver - a fork of Manymail.
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../kit/kit_colors.dart';
import '../../kit/kit_widgets.dart';
import '../../l10n/app_localizations.dart';

/// "What's new": CHANGELOG.md, bundled with the app, in the app's language.
class WhatsNewScreen extends StatelessWidget {
  const WhatsNewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final french = Localizations.localeOf(context).languageCode == 'fr';
    return Scaffold(
      appBar: KitSecondaryHeader(title: l.whatsNew),
      body: FutureBuilder<String>(
        future: rootBundle.loadString('CHANGELOG.md'),
        builder: (context, snapshot) {
          final source = snapshot.data;
          if (source == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final releases = parseChangelog(source, french: french);
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              for (final release in releases) ...[
                KitSectionTitle(release.title),
                KitCard(
                  padding: const EdgeInsets.all(16),
                  children: [
                    for (final line in release.lines)
                      _Line(line: line),
                  ],
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.line});

  final ChangelogLine line;

  @override
  Widget build(BuildContext context) {
    final c = KitColors.of(context);
    final style = Theme.of(
      context,
    ).textTheme.bodyMedium?.copyWith(color: c.text, height: 1.35);
    final spans = <TextSpan>[
      for (final (i, part) in line.text.split('**').indexed)
        TextSpan(
          text: part,
          style: i.isOdd ? const TextStyle(fontWeight: FontWeight.w600) : null,
        ),
    ];
    final body = Text.rich(TextSpan(children: spans), style: style);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: line.bullet
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('•  ', style: style?.copyWith(color: c.accent)),
                Expanded(child: body),
              ],
            )
          : body,
    );
  }
}

/// One release: its heading ("0.2 — décembre 2026") and its lines in one
/// language.
@immutable
class ChangelogRelease {
  const ChangelogRelease(this.title, this.lines);

  final String title;
  final List<ChangelogLine> lines;
}

@immutable
class ChangelogLine {
  const ChangelogLine(this.text, {this.bullet = false});

  final String text;
  final bool bullet;
}

/// Reads CHANGELOG.md: `## version`, then `### Français` and `### English`.
/// Keeps the [french] or English part of each release; a release written in
/// one language only shows that one.
@visibleForTesting
List<ChangelogRelease> parseChangelog(String source, {required bool french}) {
  final releases = <ChangelogRelease>[];
  String? title;
  final wanted = <ChangelogLine>[];
  final other = <ChangelogLine>[];
  bool? inWanted;

  void flush() {
    if (title != null) {
      releases.add(
        ChangelogRelease(title, List.of(wanted.isEmpty ? other : wanted)),
      );
    }
    wanted.clear();
    other.clear();
    inWanted = null;
  }

  for (final raw in source.split('\n')) {
    final line = raw.trimRight();
    if (line.startsWith('## ')) {
      flush();
      title = line.substring(3).trim();
    } else if (line.startsWith('### ')) {
      final isFrench = line.toLowerCase().contains('fran');
      inWanted = isFrench == french;
    } else if (title != null && line.trim().isNotEmpty) {
      final bullet = line.startsWith('- ');
      final entry = ChangelogLine(
        bullet ? line.substring(2).trim() : line.trim(),
        bullet: bullet,
      );
      if (inWanted ?? true) {
        wanted.add(entry);
      } else {
        other.add(entry);
      }
    }
  }
  flush();
  return releases;
}
