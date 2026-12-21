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

import '../features/compose/compose_screen.dart';
import '../features/domains/domain_editor_screen.dart';
import '../features/domains/domain_list_screen.dart';
import '../features/domains/preset_editor_screen.dart';
import '../features/domains/preset_list_screen.dart';
import '../features/drafts/drafts_screen.dart';
import '../features/outbox/outbox_screen.dart';
import '../features/sent/sent_log_screen.dart';
import '../features/settings/about_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/settings/whats_new_screen.dart';
import '../features/shell/home_shell.dart';

/// Route paths, in one place so screens never hand-write a string.
abstract final class Routes {
  static const String compose = '/compose';
  static const String drafts = '/drafts';
  static const String outbox = '/outbox';
  static const String sent = '/sent';
  static const String domains = '/domains';
  static const String settings = '/settings';
  static const String about = '/settings/about';
  static const String whatsNew = '/settings/about/whats-new';
  static const String newDomain = '/domains/new';

  static String editDraft(int id) => '/compose?draft=$id';

  /// A blank composer that is guaranteed to be a new screen, even when a
  /// composer is already showing (after "Discard", or for a share).
  static String freshCompose() =>
      '/compose?new=${DateTime.now().microsecondsSinceEpoch}';
  static String editDomain(int id) => '/domains/$id/edit';
  static String presets(int id) => '/domains/$id/presets';
  static String newPreset(int domainId) => '/domains/$domainId/presets/new';
  static String editPreset(int domainId, int presetId) =>
      '/domains/$domainId/presets/$presetId';
}

final _shellKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>(
  (ref) => GoRouter(
    initialLocation: Routes.compose,
    // Any address the app does not know (an old link, a file handed over by
    // another app) lands on the composer instead of an error page.
    onException: (context, state, router) => router.go(Routes.compose),
    routes: [
      // Destinations inside the bottom navigation bar.
      ShellRoute(
        navigatorKey: _shellKey,
        builder: (context, state, child) => HomeShell(child: child),
        routes: [
          GoRoute(
            path: Routes.compose,
            builder: (context, state) {
              final raw = state.uri.queryParameters['draft'];
              final fresh = state.uri.queryParameters['new'];
              return ComposeScreen(
                // A new key per draft, or per fresh composer, forces a new
                // compose state instead of reusing the one on screen.
                key: ValueKey('$raw|$fresh'),
                draftId: raw == null ? null : int.tryParse(raw),
              );
            },
          ),
          GoRoute(
            path: Routes.drafts,
            builder: (context, state) => const DraftsScreen(),
          ),
          GoRoute(
            path: Routes.outbox,
            builder: (context, state) => const OutboxScreen(),
          ),
          GoRoute(
            path: Routes.sent,
            builder: (context, state) => const SentLogScreen(),
          ),
        ],
      ),

      // Secondary screens, pushed over the shell with a back arrow.
      GoRoute(
        path: Routes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: Routes.about,
        builder: (context, state) => const AboutScreen(),
      ),
      GoRoute(
        path: Routes.whatsNew,
        builder: (context, state) => const WhatsNewScreen(),
      ),
      GoRoute(
        path: Routes.domains,
        builder: (context, state) => const DomainListScreen(),
      ),
      GoRoute(
        path: '/domains/new',
        builder: (context, state) => const DomainEditorScreen(),
      ),
      GoRoute(
        path: '/domains/:id/edit',
        builder: (context, state) => DomainEditorScreen(
          domainId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/domains/:id/presets',
        builder: (context, state) =>
            PresetListScreen(domainId: int.parse(state.pathParameters['id']!)),
        routes: [
          GoRoute(
            path: 'new',
            builder: (context, state) => PresetEditorScreen(
              domainId: int.parse(state.pathParameters['id']!),
            ),
          ),
          GoRoute(
            path: ':presetId',
            builder: (context, state) => PresetEditorScreen(
              domainId: int.parse(state.pathParameters['id']!),
              presetId: int.parse(state.pathParameters['presetId']!),
            ),
          ),
        ],
      ),
    ],
  ),
);
