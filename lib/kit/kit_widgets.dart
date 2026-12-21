// MailGyver - a fork of Manymail.
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_localizations.dart';
import 'app_icon.dart';
import 'kit_colors.dart';
import 'kit_theme.dart';

/// The home screen's header: line icon and name on the left, the settings
/// cog on the right, with up to two [actions] in between.
///
/// The name is in Outfit: its first half light and grey, its second bold and
/// in the accent colour.
class KitHomeHeader extends StatelessWidget implements PreferredSizeWidget {
  const KitHomeHeader({
    required this.onSettings,
    this.actions = const [],
    super.key,
  });

  final VoidCallback onSettings;
  final List<Widget> actions;

  @override
  Size get preferredSize => const Size.fromHeight(74);

  @override
  Widget build(BuildContext context) {
    final c = KitColors.of(context);
    final l = AppLocalizations.of(context);
    final name = l.appNameStart + l.appNameEnd;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: kitBars(context),
      child: Material(
        color: c.background,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 16, 10),
            child: Row(
              children: [
                IconTheme(
                  data: IconThemeData(color: c.text),
                  child: const AppLineIcon(),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Semantics(
                    header: true,
                    label: name,
                    excludeSemantics: true,
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: l.appNameStart,
                            style: TextStyle(
                              fontWeight: FontWeight.w300,
                              color: c.textSecondary,
                            ),
                          ),
                          TextSpan(
                            text: l.appNameEnd,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: c.accent,
                            ),
                          ),
                        ],
                      ),
                      style: const TextStyle(
                        fontFamily: outfitFamily,
                        fontSize: 25,
                        letterSpacing: -0.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                ...actions,
                KitRoundButton(
                  icon: Icons.settings_outlined,
                  label: l.settings,
                  onPressed: onSettings,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A round icon button on the card colour (the home screen's cog). Its touch
/// area is 48 dp.
class KitRoundButton extends StatelessWidget {
  const KitRoundButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = KitColors.of(context);
    return IconButton(
      tooltip: label,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: c.card,
        foregroundColor: c.text,
        fixedSize: const Size.square(44),
      ),
      icon: Icon(icon),
    );
  }
}
