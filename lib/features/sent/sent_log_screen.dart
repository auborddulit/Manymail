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
import 'package:intl/intl.dart';

import '../../data/models/outgoing_message.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/labels.dart';
import '../../providers.dart';
import '../../routing/app_router.dart';
import 'sent_detail_sheet.dart';

/// A local record of everything successfully sent.
///
/// Nothing here comes from a server — there is no IMAP in this app. These are
/// the messages this device sent, with the identity each was sent from.
class SentLogScreen extends ConsumerStatefulWidget {
  const SentLogScreen({super.key});

  @override
  ConsumerState<SentLogScreen> createState() => _SentLogScreenState();
}

class _SentLogScreenState extends ConsumerState<SentLogScreen> {
  final _search = TextEditingController();

  /// Kept in local state and passed to the provider family, so each distinct
  /// search is its own query.
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sent = ref.watch(sentMessagesProvider(_query));
    final l = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l.tabSent),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'clear') _confirmClearAll();
            },
            itemBuilder: (context) => [
              PopupMenuItem(value: 'clear', child: Text(l.clearSentLog)),
            ],
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: TextField(
              controller: _search,
              decoration: InputDecoration(
                hintText: l.searchSent,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _search.clear();
                          setState(() => _query = '');
                        },
                      ),
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
        ),
      ),
      body: sent.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(l.loadFailed)),
        data: (messages) => messages.isEmpty
            ? _Empty(searching: _search.text.isNotEmpty)
            : ListView.separated(
                itemCount: messages.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) =>
                    _SentTile(message: messages[index]),
              ),
      ),
    );
  }

  Future<void> _confirmClearAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context).clearSentTitle),
        content: Text(AppLocalizations.of(context).clearSentBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(AppLocalizations.of(context).cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(AppLocalizations.of(context).clear),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await ref.read(messageRepositoryProvider).deleteAllSent();
    }
  }
}

class _SentTile extends ConsumerWidget {
  const _SentTile({required this.message});

  final OutgoingMessage message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);
    return ListTile(
      title: Text(
        l.subjectOrPlaceholder(message),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // The From identity is shown first: which address a message went out
          // as is the thing this app is for.
          Text(
            message.fromHeader,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.primary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            l.recipients(message),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
      isThreeLine: true,
      trailing: Text(
        _formatDate(l, message.sentAt ?? message.updatedAt),
        style: theme.textTheme.bodySmall,
      ),
      onTap: () => showSentDetailSheet(context: context, message: message),
    );
  }
}

/// Short relative-ish date, enough to scan a list by.
String _formatDate(AppLocalizations l, DateTime when) {
  final now = DateTime.now();
  final sameDay =
      when.year == now.year && when.month == now.month && when.day == now.day;
  return sameDay
      ? DateFormat.Hm(l.localeName).format(when)
      : DateFormat.MMMd(l.localeName).format(when);
}

class _Empty extends StatelessWidget {
  const _Empty({required this.searching});

  final bool searching;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            searching ? Icons.search_off : Icons.outbox_outlined,
            size: 56,
          ),
          const SizedBox(height: 16),
          Text(
            searching ? l.nothingMatches : l.nothingSentTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (!searching) ...[
            const SizedBox(height: 8),
            Text(l.nothingSentBody, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => context.go(Routes.compose),
              icon: const Icon(Icons.edit_outlined),
              label: Text(l.writeMail),
            ),
          ],
        ],
      ),
    ),
  );
  }
}
