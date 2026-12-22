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
import '../../kit/kit_widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/labels.dart';
import '../../providers.dart';
import '../../routing/app_router.dart';
import 'domain_actions.dart';

/// Lists configured domains. Tapping one edits it, its ⋮ opens the choices,
/// and a long press drags it to a new place in the list.
class DomainListScreen extends ConsumerWidget {
  const DomainListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final domains = ref.watch(domainsProvider);
    final l = AppLocalizations.of(context);

    return Scaffold(
      appBar: KitSecondaryHeader(title: l.domains),
      floatingActionButton: domains.value?.isEmpty ?? true
          ? null
          : FloatingActionButton.extended(
              onPressed: () => context.push(Routes.newDomain),
              icon: const Icon(Icons.add),
              label: Text(l.addShort),
            ),
      body: domains.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => _ErrorView(error: error),
        data: (items) => items.isEmpty
            ? const _EmptyView()
            : _DomainList(domains: items),
      ),
    );
  }
}

class _DomainList extends ConsumerWidget {
  const _DomainList({required this.domains});

  final List<MailDomain> domains;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return ReorderableListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
      header: Padding(
        padding: const EdgeInsets.only(bottom: 2),
        child: KitSectionTitle(l.yourDomains),
      ),
      footer: Padding(
        padding: const EdgeInsets.fromLTRB(10, 12, 10, 0),
        child: KitHelp(l.domainsReorderHint),
      ),
      itemCount: domains.length,
      // onReorderItem already accounts for the removal at oldIndex.
      onReorderItem: (int oldIndex, int newIndex) {
        final ids = domains.map((MailDomain d) => d.id).toList();
        final moved = ids.removeAt(oldIndex);
        ids.insert(newIndex, moved);
        unawaited(ref.read(domainRepositoryProvider).reorder(ids));
      },
      itemBuilder: (context, index) {
        final domain = domains[index];
        return Padding(
          key: ValueKey(domain.id),
          padding: const EdgeInsets.only(bottom: 10),
          child: _DomainCard(domain: domain),
        );
      },
    );
  }
}

class _DomainCard extends ConsumerWidget {
  const _DomainCard({required this.domain});

  final MailDomain domain;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final kit = KitColors.of(context);
    final l = AppLocalizations.of(context);
    final small = theme.textTheme.bodySmall?.copyWith(color: kit.textSecondary);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(Routes.editDomain(domain.id)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: kit.accentSoft,
                foregroundColor: kit.onAccentSoft,
                child: Text(
                  domain.label.isEmpty ? '?' : domain.label[0].toUpperCase(),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(domain.label, style: theme.textTheme.bodyLarge),
                        if (domain.isDefault) _Pill(label: l.defaultChip),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text('@${domain.domain}', style: small),
                    Text(
                      '${domain.host}:${domain.port} · ${l.security(domain.security)}',
                      style: small,
                    ),
                    if (domain.sendsCredentialsInCleartext)
                      Text(
                        l.cleartextWarning,
                        style: small?.copyWith(color: kit.error),
                      ),
                  ],
                ),
              ),
              IconButton(
                tooltip: l.domainActions,
                icon: Icon(Icons.more_vert, color: kit.textSecondary),
                onPressed: () => showDomainActions(context, ref, domain),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Default", on the soft accent.
class _Pill extends StatelessWidget {
  const _Pill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final kit = KitColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: kit.accentSoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: kit.onAccentSoft,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.alternate_email, size: 56),
          const SizedBox(height: 16),
          Text(
            l.noDomainsTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(l.noDomainsBody, textAlign: TextAlign.center),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => context.push(Routes.newDomain),
            icon: const Icon(Icons.add),
            label: Text(l.domainAdd),
          ),
        ],
      ),
    ),
  );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(AppLocalizations.of(context).domainsNotLoaded),
    ),
  );
}
