// MailGyver - a fork of Manymail.
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'kit_colors.dart';

/// Outfit (SIL OFL 1.1), kept for the app name. Bundled, never downloaded.
const String outfitFamily = 'Outfit';

/// The kit's theme, as the Compose kit builds it.
///
/// [phone] is the phone's own colour scheme (Android 12 and later), used when
/// the accent is [Accent.system]. Without one, system falls back to teal.
ThemeData kitTheme({
  required Brightness brightness,
  required Accent accent,
  ColorScheme? phone,
}) {
  final dark = brightness == Brightness.dark;
  var tints = fixedTints(accent, dark: dark);
  if (accent == Accent.system && phone != null) {
    tints = Tints(
      phone.primary,
      phone.primaryContainer,
      phone.onPrimaryContainer,
      phone.onPrimary,
    );
  }
  final c = KitColors.from(tints, dark: dark);

  final scheme =
      (dark ? const ColorScheme.dark() : const ColorScheme.light()).copyWith(
        primary: c.accent,
        onPrimary: c.onAccent,
        primaryContainer: c.accentSoft,
        onPrimaryContainer: c.onAccentSoft,
        secondary: c.accent,
        onSecondary: c.onAccent,
        secondaryContainer: c.accentSoft,
        onSecondaryContainer: c.onAccentSoft,
        tertiary: c.accent,
        onTertiary: c.onAccent,
        tertiaryContainer: c.accentSoft,
        onTertiaryContainer: c.onAccentSoft,
        surface: c.background,
        onSurface: c.text,
        onSurfaceVariant: c.textSecondary,
        surfaceTint: Colors.transparent,
        surfaceBright: c.background,
        surfaceDim: c.card,
        surfaceContainerLowest: c.background,
        surfaceContainerLow: c.card,
        surfaceContainer: c.card,
        surfaceContainerHigh: c.card,
        surfaceContainerHighest: c.card,
        outline: c.textMuted,
        outlineVariant: c.divider,
        error: c.error,
        onError: c.background,
        inversePrimary: c.accent,
      );

  const radius = BorderRadius.all(Radius.circular(16));
  const shape = RoundedRectangleBorder(borderRadius: radius);

  // The phone's bars stay see-through, with dark icons on light and light
  // icons on dark, even when the theme is forced against the phone's.
  final bars = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarContrastEnforced: false,
    statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
    statusBarBrightness: brightness,
    systemNavigationBarIconBrightness: dark
        ? Brightness.light
        : Brightness.dark,
  );

  final base = ThemeData(
    colorScheme: scheme,
    brightness: brightness,
    useMaterial3: true,
  );

  return base.copyWith(
    scaffoldBackgroundColor: c.background,
    extensions: [c],
    // Sizes only: the font stays the phone's, at the size chosen there.
    textTheme: base.textTheme.copyWith(
      headlineLarge: base.textTheme.headlineLarge?.copyWith(
        fontSize: 30,
        fontWeight: FontWeight.bold,
        letterSpacing: -0.5,
      ),
      headlineMedium: base.textTheme.headlineMedium?.copyWith(
        fontSize: 26,
        fontWeight: FontWeight.bold,
      ),
      titleLarge: base.textTheme.titleLarge?.copyWith(
        fontSize: 21,
        fontWeight: FontWeight.w500,
      ),
      titleMedium: base.textTheme.titleMedium?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w500,
      ),
      bodyLarge: base.textTheme.bodyLarge?.copyWith(fontSize: 16),
      bodyMedium: base.textTheme.bodyMedium?.copyWith(fontSize: 15),
      bodySmall: base.textTheme.bodySmall?.copyWith(fontSize: 13),
      labelLarge: base.textTheme.labelLarge?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w500,
      ),
      labelMedium: base.textTheme.labelMedium?.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
      labelSmall: base.textTheme.labelSmall?.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: c.background,
      foregroundColor: c.text,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      systemOverlayStyle: bars,
      titleTextStyle: base.textTheme.titleLarge?.copyWith(
        fontSize: 21,
        fontWeight: FontWeight.w500,
        color: c.text,
      ),
    ),
    cardTheme: CardThemeData(
      color: c.card,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: shape,
      clipBehavior: Clip.antiAlias,
    ),
    dividerTheme: DividerThemeData(color: c.divider, thickness: 1, space: 1),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.card,
      isDense: true,
      border: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide.none,
      ),
      enabledBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide(color: c.accent, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide(color: c.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide(color: c.error, width: 1.5),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: shape,
        minimumSize: const Size(64, 48),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: shape,
        minimumSize: const Size(64, 48),
        foregroundColor: c.accent,
        side: BorderSide(color: c.divider),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: c.accent,
      foregroundColor: c.onAccent,
      elevation: 2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(18)),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      indicatorColor: c.accentSoft,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? c.onAccentSoft
              : c.textSecondary,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontSize: 12,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w600
              : FontWeight.w500,
          color: states.contains(WidgetState.selected)
              ? c.text
              : c.textSecondary,
        ),
      ),
    ),
    listTileTheme: const ListTileThemeData(
      contentPadding: EdgeInsets.symmetric(horizontal: 16),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.background,
      surfaceTintColor: Colors.transparent,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.background,
      surfaceTintColor: Colors.transparent,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      backgroundColor: c.text,
      contentTextStyle: TextStyle(color: c.background, fontSize: 15),
      // The banner is the text colour, so the soft accent reads on it in
      // both themes.
      actionTextColor: c.accentSoft,
    ),
  );
}

/// The see-through bars for a screen without an app bar.
SystemUiOverlayStyle kitBars(BuildContext context) =>
    Theme.of(context).appBarTheme.systemOverlayStyle!;
