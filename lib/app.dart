// MailGyver - a fork of Manymail.
// Copyright (C) 2026 Bunny Pranav
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/share_intake.dart';
import 'features/lock/lock_gate.dart';
import 'kit/kit_colors.dart';
import 'kit/kit_theme.dart';
import 'kit/kit_widgets.dart';
import 'l10n/app_localizations.dart';
import 'providers.dart';
import 'routing/app_router.dart';

/// MailGyver — send mail from any address on your own domains.
class MailGyverApp extends ConsumerStatefulWidget {
  const MailGyverApp({super.key});

  @override
  ConsumerState<MailGyverApp> createState() => _MailGyverAppState();
}

class _MailGyverAppState extends ConsumerState<MailGyverApp> {
  /// Kept here: `ref` can no longer be read once the app is closing.
  late final ShareIntake _intake;

  @override
  void initState() {
    super.initState();
    _intake = ref.read(shareIntakeProvider)
      ..pending.addListener(_showComposerForShare)
      ..start();
  }

  @override
  void dispose() {
    _intake.pending.removeListener(_showComposerForShare);
    super.dispose();
  }

  /// A share goes into a new message, never into a draft being edited: when
  /// anything other than a blank composer is on screen, open one.
  void _showComposerForShare() {
    if (ref.read(shareIntakeProvider).pending.value == null) return;
    final router = ref.read(routerProvider);
    final uri = router.routerDelegate.currentConfiguration.uri;
    final onBlankComposer =
        uri.path == Routes.compose && !uri.queryParameters.containsKey('draft');
    if (!onBlankComposer) router.go(Routes.freshCompose());
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final settings = ref.watch(settingsProvider).value;
    final accent = settings?.accent ?? Accent.system;
    final theme = settings?.theme ?? ThemeChoice.system;
    // The phone's own colours (Android 12 and later), read from Android
    // itself: no Google service involved. Null elsewhere, and system then
    // shows teal.
    return DynamicColorBuilder(
      builder: (phoneLight, phoneDark) => MaterialApp.router(
        onGenerateTitle: (context) {
          final l = AppLocalizations.of(context);
          return l.appNameStart + l.appNameEnd;
        },
        debugShowCheckedModeBanner: false,
        routerConfig: router,
        locale: settings?.language.locale,
        supportedLocales: AppLocalizations.supportedLocales,
        // The rich-text toolbar looks up its button tooltips here.
        localizationsDelegates: const [
          AppLocalizations.delegate,
          FlutterQuillLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        themeMode: theme.mode,
        theme: kitTheme(
          brightness: Brightness.light,
          accent: accent,
          phone: phoneLight,
        ),
        darkTheme: kitTheme(
          brightness: Brightness.dark,
          accent: accent,
          phone: phoneDark,
        ),
        // Everything behind the optional app lock.
        builder: (context, child) => PhoneColour(
          available: phoneLight != null,
          child: LockGate(child: child ?? const SizedBox()),
        ),
      ),
    );
  }
}
