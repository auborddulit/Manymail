// MailGyver - a fork of Manymail.
// Copyright (C) 2026 Bunny Pranav
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'features/lock/lock_gate.dart';
import 'providers.dart';
import 'routing/app_router.dart';

/// MailGyver — send mail from any address on your own domains.
class MailGyverApp extends ConsumerStatefulWidget {
  const MailGyverApp({super.key});

  @override
  ConsumerState<MailGyverApp> createState() => _MailGyverAppState();
}

class _MailGyverAppState extends ConsumerState<MailGyverApp> {

  /// Seed for the Material 3 palette.
  ///
  /// A light blue drawn from the app icon, which is indigo. The icon's own
  /// colour is deliberately not used as the seed: at Material 3's tone 40 it
  /// lands on a dark navy, which is heavier than this app wants to feel. This
  /// hue sits between the icon's indigo and a sky blue, so the two read as
  /// related without the UI going dark.
  static const Color _seed = Color(0xFF3D7FD6);

  @override
  void initState() {
    super.initState();
    final intake = ref.read(shareIntakeProvider);
    intake.pending.addListener(_showComposerForShare);
    intake.start();
  }

  @override
  void dispose() {
    ref.read(shareIntakeProvider).pending.removeListener(_showComposerForShare);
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
    return MaterialApp.router(
      title: 'MailGyver',
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      // The rich-text toolbar looks up its button tooltips here.
      localizationsDelegates: const [
        FlutterQuillLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      // Everything behind the optional app lock.
      builder: (context, child) => LockGate(child: child ?? const SizedBox()),
    );
  }

  ThemeData _theme(Brightness brightness) {
    // `vibrant` rather than the default `tonalSpot`: tonalSpot desaturates a
    // blue seed into a greyish slate, which reads darker and duller than the
    // teal it replaced. Vibrant keeps a clean, saturated accent against light
    // containers, which is the character this palette is after.
    final scheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.vibrant,
    );
    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
        isDense: true,
      ),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: 16),
      ),
    );
  }
}
