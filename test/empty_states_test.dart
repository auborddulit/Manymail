// MailGyver - a fork of Manymail.
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mailgyver/data/db/database.dart';
import 'package:mailgyver/features/drafts/drafts_screen.dart';
import 'package:mailgyver/features/outbox/outbox_screen.dart';
import 'package:mailgyver/kit/kit_colors.dart';
import 'package:mailgyver/kit/kit_theme.dart';
import 'package:mailgyver/l10n/app_localizations.dart';
import 'package:mailgyver/l10n/app_localizations_fr.dart';
import 'package:mailgyver/providers.dart';
import 'package:mailgyver/routing/app_router.dart';

void main() {
  final fr = AppLocalizationsFr();

  for (final (name, screen, title) in [
    ('Drafts', const DraftsScreen(), fr.noDraftsTitle),
    ('To send', const OutboxScreen(), fr.noOutboxTitle),
  ]) {
    testWidgets('an empty $name offers to write a mail', (tester) async {
      final db = MailGyverDatabase.forTesting(NativeDatabase.memory());
      final router = GoRouter(
        initialLocation: '/list',
        routes: [
          GoRoute(path: '/list', builder: (_, _) => screen),
          GoRoute(
            path: Routes.compose,
            builder: (_, _) => const Scaffold(body: Text('écrire')),
          ),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: MaterialApp.router(
            routerConfig: router,
            locale: const Locale('fr'),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            theme: kitTheme(brightness: Brightness.light, accent: Accent.teal),
          ),
        ),
      );
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
      }
      expect(find.text(title), findsOneWidget);

      await tester.tap(find.text(fr.writeMail));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('écrire'), findsOneWidget);

      // Unmounted so its database streams stop; closing the in-memory
      // database here would never return inside the test zone.
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }
}
