// MailGyver - a fork of Manymail.
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/licensing.dart';
import '../../data/models/mail_domain.dart';
import '../../kit/app_icon.dart';
import '../../kit/kit_colors.dart';
import '../../kit/kit_theme.dart';
import '../../kit/kit_widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../routing/app_router.dart';

/// The About screen, in the kit's fixed order: identity, version, what the
/// app sends over the Internet, licence and source, then credits.
class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = KitColors.of(context);
    final text = Theme.of(context).textTheme;
    final hosts = {
      for (final d in ref.watch(domainsProvider).value ?? const <MailDomain>[])
        d.host,
    }.where((h) => h.isNotEmpty).join(' · ');

    return Scaffold(
      appBar: KitSecondaryHeader(title: l.about),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        children: [
          IconTheme(
            data: IconThemeData(color: c.text),
            child: const Center(
              child: AppLineIcon(size: 72, strokeWidth: 1.1),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: l.appNameStart,
                    style: TextStyle(
                      fontWeight: FontWeight.w300,
                      color: c.textSecondary,
                    ),
                  ),
                  TextSpan(
                    text: l.appNameEnd,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: c.accent,
                    ),
                  ),
                ],
              ),
              style: const TextStyle(fontFamily: outfitFamily, fontSize: 32),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l.tagline,
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(
              color: c.textSecondary,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 20),
          KitCard(
            children: [
              KitRow(title: l.version, value: Licensing.version),
              const KitDivider(),
              KitRow(
                title: l.whatsNew,
                chevron: true,
                onTap: () => context.push(Routes.whatsNew),
              ),
            ],
          ),

          KitSectionTitle(l.internetTitle),
          KitCard(
            children: [
              KitRow(
                title: l.internetServers,
                subtitle: hosts.isEmpty
                    ? l.internetServersHelp
                    : '$hosts\n${l.internetServersHelp}',
              ),
              const KitDivider(),
              KitRow(
                title: l.internetImages,
                subtitle: l.internetImagesHelp,
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
            child: KitHelp(l.internetNothingElse),
          ),

          const SizedBox(height: 16),
          KitCard(
            children: [
              KitRow(
                title: l.licence,
                subtitle: l.licenceHelp,
                value: 'GPL-3.0',
                chevron: true,
                onTap: () => _showLicences(context),
              ),
              const KitDivider(),
              KitRow(
                title: l.sourceCode,
                value: 'GitHub',
                chevron: true,
                onTap: () => _open(context, Licensing.sourceUrl),
              ),
              const KitDivider(),
              KitRow(title: l.author, value: 'auborddulit'),
              const KitDivider(),
              KitRow(
                title: l.libraries,
                subtitle: l.librariesHelp,
                chevron: true,
                onTap: () => _showLicences(context),
              ),
            ],
          ),

          const SizedBox(height: 20),
          Text(
            '${l.creditFork}\n${l.creditFont}',
            textAlign: TextAlign.center,
            style: text.labelSmall?.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Future<void> _open(BuildContext context, String url) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final opened = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!opened) {
      messenger.showSnackBar(SnackBar(content: Text(l.linkNotOpened(url))));
    }
  }
}

/// Flutter's licences page, seeded with MailGyver's own identity so the GPL
/// notice appears above the bundled packages' licences.
void _showLicences(BuildContext context) {
  showLicensePage(
    context: context,
    applicationName: Licensing.appName,
    applicationVersion: Licensing.version,
    applicationLegalese: Licensing.legalese,
    applicationIcon: Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: IconTheme(
        data: IconThemeData(color: KitColors.of(context).text),
        child: const AppLineIcon(size: 56, strokeWidth: 1.2),
      ),
    ),
  );
}
