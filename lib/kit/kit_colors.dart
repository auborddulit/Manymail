// MailGyver - a fork of Manymail.
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import 'package:flutter/material.dart';

// The only file of the app that holds colour codes. Same values as the
// auborddulit kit (kit-graphisme-app, Couleurs.kt and kit_couleurs.xml):
// change them together.

/// Light, dark, or whatever the phone says. [key] is what is stored: it never
/// changes.
enum ThemeChoice {
  system('systeme'),
  light('clair'),
  dark('sombre');

  const ThemeChoice(this.key);
  final String key;

  /// An unknown or missing value gives [system], never a crash.
  static ThemeChoice fromKey(String? key) =>
      values.firstWhere((c) => c.key == key, orElse: () => system);

  ThemeMode get mode => switch (this) {
    system => ThemeMode.system,
    light => ThemeMode.light,
    dark => ThemeMode.dark,
  };
}

/// The app's language: the phone's, or one chosen. [key] is what is stored.
enum AppLanguage {
  system('systeme', null),
  french('fr', Locale('fr')),
  english('en', Locale('en'));

  const AppLanguage(this.key, this.locale);
  final String key;

  /// Null follows the phone.
  final Locale? locale;

  static AppLanguage fromKey(String? key) =>
      values.firstWhere((l) => l.key == key, orElse: () => system);
}

/// The accent colour. [system] is the phone's own colour (Material You), or
/// teal on Android 10 and 11, which have none. [key] is what is stored.
enum Accent {
  system('systeme'),
  teal('sarcelle'),
  blue('bleu'),
  plum('prune'),
  copper('cuivre'),
  ochre('ocre'),
  green('vert');

  const Accent(this.key);
  final String key;

  static Accent fromKey(String? key) =>
      values.firstWhere((a) => a.key == key, orElse: () => system);
}

/// The four tints of an accent: the accent, its soft background, the text on
/// that background, and the text on the accent itself.
@immutable
class Tints {
  const Tints(this.accent, this.soft, this.onSoft, this.onAccent);

  final Color accent;
  final Color soft;
  final Color onSoft;
  final Color onAccent;
}

/// The fixed tints of an accent. [Accent.system] borrows teal's.
Tints fixedTints(Accent accent, {required bool dark}) {
  Tints t(int a, int s, int os, int oa) =>
      Tints(Color(a), Color(s), Color(os), Color(oa));
  return switch (accent) {
    Accent.system || Accent.teal =>
      dark
          ? t(0xFF4FD1C1, 0xFF123230, 0xFF7EE3D6, 0xFF06201D)
          : t(0xFF0F6E66, 0xFFE2F0EE, 0xFF0B5750, 0xFFFFFFFF),
    Accent.blue =>
      dark
          ? t(0xFF8AB4F8, 0xFF1A2A44, 0xFFAFCBFA, 0xFF0A1F44)
          : t(0xFF1D5FC2, 0xFFE3ECFA, 0xFF164A98, 0xFFFFFFFF),
    Accent.plum =>
      dark
          ? t(0xFFD0BCFF, 0xFF2B2340, 0xFFE0D2FF, 0xFF21005D)
          : t(0xFF6750A4, 0xFFEDE7F6, 0xFF4F378B, 0xFFFFFFFF),
    Accent.copper =>
      dark
          ? t(0xFFF0A060, 0xFF3A2614, 0xFFFFC896, 0xFF3A1A00)
          : t(0xFFA3520F, 0xFFFBEBDC, 0xFF7A3A08, 0xFFFFFFFF),
    Accent.ochre =>
      dark
          ? t(0xFFE8B02E, 0xFF3A2C08, 0xFFF5CF6E, 0xFF2B1D00)
          : t(0xFF8A6400, 0xFFF8EDD2, 0xFF5C4300, 0xFFFFFFFF),
    Accent.green =>
      dark
          ? t(0xFF8FD694, 0xFF1B3020, 0xFFB0E5B3, 0xFF0A2E0F)
          : t(0xFF2E7D32, 0xFFE4F2E5, 0xFF22602A, 0xFFFFFFFF),
  };
}

/// Every colour a screen needs, read with `KitColors.of(context)`, never as a
/// colour code.
@immutable
class KitColors extends ThemeExtension<KitColors> {
  const KitColors({
    required this.background,
    required this.card,
    required this.text,
    required this.textSecondary,
    required this.textMuted,
    required this.divider,
    required this.accent,
    required this.accentSoft,
    required this.onAccentSoft,
    required this.onAccent,
    required this.error,
    required this.dark,
  });

  factory KitColors.from(Tints t, {required bool dark}) => dark
      ? KitColors(
          background: const Color(0xFF000000),
          card: const Color(0xFF161616),
          text: const Color(0xFFECEFEE),
          textSecondary: const Color(0xFFA3ADB0),
          textMuted: const Color(0xFF6F7A7E),
          divider: const Color(0xFF2A3134),
          accent: t.accent,
          accentSoft: t.soft,
          onAccentSoft: t.onSoft,
          onAccent: t.onAccent,
          error: const Color(0xFFF2B8B5),
          dark: true,
        )
      : KitColors(
          background: const Color(0xFFFFFFFF),
          card: const Color(0xFFF3F3F3),
          text: const Color(0xFF14181A),
          textSecondary: const Color(0xFF566064),
          textMuted: const Color(0xFF798286),
          divider: const Color(0xFFDFE3E1),
          accent: t.accent,
          accentSoft: t.soft,
          onAccentSoft: t.onSoft,
          onAccent: t.onAccent,
          error: const Color(0xFFB3261E),
          dark: false,
        );

  /// Screen background.
  final Color background;

  /// Cards, fields, round buttons.
  final Color card;
  final Color text;

  /// Help text, values, section titles.
  final Color textSecondary;

  /// Chevrons, quiet outlines.
  final Color textMuted;
  final Color divider;
  final Color accent;

  /// Soft accent background: chips, the active tab, call-outs.
  final Color accentSoft;
  final Color onAccentSoft;
  final Color onAccent;

  /// Errors and deletions: never follows the accent.
  final Color error;
  final bool dark;

  static KitColors of(BuildContext context) =>
      Theme.of(context).extension<KitColors>()!;

  @override
  KitColors copyWith() => this;

  @override
  KitColors lerp(covariant KitColors? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return KitColors(
      background: l(background, other.background),
      card: l(card, other.card),
      text: l(text, other.text),
      textSecondary: l(textSecondary, other.textSecondary),
      textMuted: l(textMuted, other.textMuted),
      divider: l(divider, other.divider),
      accent: l(accent, other.accent),
      accentSoft: l(accentSoft, other.accentSoft),
      onAccentSoft: l(onAccentSoft, other.onAccentSoft),
      onAccent: l(onAccent, other.onAccent),
      error: l(error, other.error),
      dark: t < 0.5 ? dark : other.dark,
    );
  }
}
