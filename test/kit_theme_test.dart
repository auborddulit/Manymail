// MailGyver - a fork of Manymail.
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mailgyver/kit/app_icon.dart';
import 'package:mailgyver/kit/kit_colors.dart';
import 'package:mailgyver/kit/kit_theme.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  test('a stored value the app does not know falls back to system', () {
    expect(Accent.fromKey('fuchsia'), Accent.system);
    expect(Accent.fromKey(null), Accent.system);
    expect(Accent.fromKey('cuivre'), Accent.copper);
    expect(ThemeChoice.fromKey('?'), ThemeChoice.system);
    expect(ThemeChoice.fromKey('sombre'), ThemeChoice.dark);
  });

  test('every accent reads at 4.5:1 on the background and the cards', () {
    for (final dark in [false, true]) {
      for (final accent in Accent.values) {
        final c = KitColors.from(fixedTints(accent, dark: dark), dark: dark);
        expect(_contrast(c.accent, c.background), greaterThan(4.5),
            reason: '$accent on background, dark: $dark');
        expect(_contrast(c.accent, c.card), greaterThan(4.5),
            reason: '$accent on card, dark: $dark');
        expect(_contrast(c.onAccent, c.accent), greaterThan(4.5),
            reason: 'text on $accent, dark: $dark');
      }
    }
  });

  test('system uses the phone colour when there is one, teal otherwise', () {
    const phone = ColorScheme.light(
      primary: Color(0xFF7A3E9D),
      onPrimary: Color(0xFFFFFFFF),
    );
    final withPhone = kitTheme(
      brightness: Brightness.light,
      accent: Accent.system,
      phone: phone,
    );
    expect(withPhone.colorScheme.primary, const Color(0xFF7A3E9D));

    final without = kitTheme(
      brightness: Brightness.light,
      accent: Accent.system,
    );
    expect(without.colorScheme.primary, const Color(0xFF0F6E66));

    // A chosen accent ignores the phone.
    final chosen = kitTheme(
      brightness: Brightness.dark,
      accent: Accent.blue,
      phone: phone,
    );
    expect(chosen.colorScheme.primary, const Color(0xFF8AB4F8));
    expect(chosen.scaffoldBackgroundColor, const Color(0xFF000000));
  });

  test('the icon drawing stays inside its 48 grid', () {
    final path = parseSvgPath(
      'M30 20 V29 A3 3 0 0 0 36 29 V26 A12 12 0 0 0 35.62 23',
    );
    final bounds = path.getBounds();
    expect(bounds.left, greaterThanOrEqualTo(29.9));
    expect(bounds.right, lessThanOrEqualTo(36.1));
    expect(bounds.bottom, closeTo(32, 0.1));
    expect(() => parseSvgPath('M0 0 Q1 1 2 2'), throwsFormatException);
  });
}
