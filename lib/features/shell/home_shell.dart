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

import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../routing/app_router.dart';

/// The bottom navigation wrapper around the app's main destinations.
///
/// Compose is first because writing is what the app is for. Domains and
/// settings are not tabs: the cog in the composer's header leads to them.
class HomeShell extends ConsumerWidget {
  const HomeShell({required this.child, super.key});

  final Widget child;

  static const List<({String path, IconData icon, IconData selected})> _tabs =
      [
        (
          path: Routes.compose,
          icon: Icons.edit_outlined,
          selected: Icons.edit,
        ),
        (
          path: Routes.drafts,
          icon: Icons.drafts_outlined,
          selected: Icons.drafts,
        ),
        (
          path: Routes.outbox,
          icon: Icons.schedule_send_outlined,
          selected: Icons.schedule_send,
        ),
        (
          path: Routes.sent,
          icon: Icons.mark_email_read_outlined,
          selected: Icons.mark_email_read,
        ),
      ];

  static String _label(AppLocalizations l, String path) => switch (path) {
    Routes.drafts => l.tabDrafts,
    Routes.outbox => l.tabOutbox,
    Routes.sent => l.tabSent,
    _ => l.tabWrite,
  };

  int _indexFor(String location) {
    var best = 0;
    var bestLength = 0;
    for (var i = 0; i < _tabs.length; i++) {
      final path = _tabs[i].path;
      if (location.startsWith(path) && path.length > bestLength) {
        best = i;
        bestLength = path.length;
      }
    }
    return best;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).uri.path;
    final outboxCount = ref.watch(outboxProvider).value?.length ?? 0;
    final draftCount = ref.watch(draftsProvider).value?.length ?? 0;
    final l = AppLocalizations.of(context);

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indexFor(location),
        onDestinationSelected: (index) => context.go(_tabs[index].path),
        destinations: [
          for (var i = 0; i < _tabs.length; i++)
            NavigationDestination(
              icon: _withBadge(
                Icon(_tabs[i].icon),
                _count(i, outboxCount, draftCount),
              ),
              selectedIcon: _withBadge(
                Icon(_tabs[i].selected),
                _count(i, outboxCount, draftCount),
              ),
              label: _label(l, _tabs[i].path),
            ),
        ],
      ),
    );
  }

  int _count(int i, int outbox, int drafts) => switch (_tabs[i].path) {
    Routes.outbox => outbox,
    Routes.drafts => drafts,
    _ => 0,
  };

  Widget _withBadge(Widget icon, int count) =>
      count == 0 ? icon : Badge(label: Text('$count'), child: icon);
}
