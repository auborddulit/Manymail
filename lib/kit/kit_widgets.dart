// MailGyver - a fork of Manymail.
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import 'dart:math' as math;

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

/// Whether the phone gives a colour of its own (Android 12 and later), so the
/// settings can say what « Système » shows.
class PhoneColour extends InheritedWidget {
  const PhoneColour({required this.available, required super.child, super.key});

  final bool available;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PhoneColour>()?.available ??
      false;

  @override
  bool updateShouldNotify(PhoneColour old) => old.available != available;
}

/// A secondary screen's header, on one line: back arrow, title, then
/// [actions]. The app name never appears here.
class KitSecondaryHeader extends StatelessWidget
    implements PreferredSizeWidget {
  const KitSecondaryHeader({
    required this.title,
    this.actions = const [],
    this.bottom,
    super.key,
  });

  final String title;
  final List<Widget> actions;
  final PreferredSizeWidget? bottom;

  @override
  Size get preferredSize =>
      Size.fromHeight(64 + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) => AppBar(
    toolbarHeight: 64,
    title: Text(title),
    actions: actions,
    bottom: bottom,
  );
}

/// The small grey title above a card ("Appearance", "The app"…).
class KitSectionTitle extends StatelessWidget {
  const KitSectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 10, top: 20, bottom: 8),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: KitColors.of(context).textSecondary,
        ),
      ),
    ),
  );
}

/// A grey card with 16 dp corners. Rows inside it are separated by
/// [KitDivider]; free content uses [padding].
class KitCard extends StatelessWidget {
  const KitCard({
    required this.children,
    this.padding = EdgeInsets.zero,
    super.key,
  });

  final List<Widget> children;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    ),
  );
}

/// A thin line between two rows of a card.
class KitDivider extends StatelessWidget {
  const KitDivider({super.key});

  @override
  Widget build(BuildContext context) => const Divider(indent: 16, endIndent: 16);
}

/// The grey explanation under a setting that is not obvious.
class KitHelp extends StatelessWidget {
  const KitHelp(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: Theme.of(context).textTheme.bodySmall?.copyWith(
      color: KitColors.of(context).textSecondary,
    ),
  );
}

/// One row of a settings card: a title, an optional grey line under it, and
/// on the right a value, a chevron when it opens something, or a switch.
class KitRow extends StatelessWidget {
  const KitRow({
    required this.title,
    this.subtitle,
    this.value,
    this.onTap,
    this.chevron = false,
    this.switchValue,
    this.onSwitch,
    this.danger = false,
    super.key,
  });

  final String title;
  final String? subtitle;
  final String? value;
  final VoidCallback? onTap;
  final bool chevron;
  final bool? switchValue;
  final ValueChanged<bool>? onSwitch;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final c = KitColors.of(context);
    final text = Theme.of(context).textTheme;
    final isSwitch = switchValue != null;
    final tap = isSwitch ? () => onSwitch?.call(!switchValue!) : onTap;
    return MergeSemantics(
      child: InkWell(
        onTap: tap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final valueWidth = constraints.maxWidth * 0.4;
                return Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: text.bodyLarge?.copyWith(
                          color: danger ? c.error : c.text,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          style: text.bodySmall?.copyWith(
                            color: c.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (value != null) ...[
                  const SizedBox(width: 12),
                  // Kept to the right edge, and never more than two fifths of
                  // the row, so a large text still leaves the title room.
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: valueWidth),
                    child: Text(
                      value!,
                      textAlign: TextAlign.end,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyMedium?.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                  ),
                ],
                if (chevron)
                  Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: Icon(Icons.chevron_right, color: c.textMuted),
                  ),
                if (isSwitch)
                  Padding(
                    padding: const EdgeInsets.only(left: 12),
                    child: Switch(value: switchValue!, onChanged: onSwitch),
                  ),
              ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// A segmented choice for 2 or 3 options: rounded, outlined, the chosen one
/// on the soft accent.
class KitSegmented<T> extends StatelessWidget {
  const KitSegmented({
    required this.options,
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onChanged;

  static const _labelStyle = TextStyle(fontSize: 14, fontWeight: FontWeight.w600);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      // With large text a label may not fit its third of the row: the
      // choices then go one under the other, each on its full line.
      final room = (constraints.maxWidth - 8) / options.length - 16;
      final fits = options.every(
        (o) => kitTextWidth(context, o.$2, _labelStyle) <= room,
      );
      return _box(context, vertical: !fits);
    },
  );

  Widget _box(BuildContext context, {required bool vertical}) {
    final c = KitColors.of(context);
    final items = [
      for (final (value, label) in options)
        _option(context, c, value, label, expand: !vertical),
    ];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.background,
        border: Border.all(color: c.divider),
        borderRadius: const BorderRadius.all(Radius.circular(12)),
      ),
      child: vertical
          ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: items)
          : Row(children: items),
    );
  }

  Widget _option(
    BuildContext context,
    KitColors c,
    T value,
    String label, {
    required bool expand,
  }) {
    final chosen = value == selected;
    final option = Semantics(
      selected: chosen,
      inMutuallyExclusiveGroup: true,
      button: true,
      child: Material(
        color: chosen ? c.accentSoft : Colors.transparent,
        borderRadius: const BorderRadius.all(Radius.circular(9)),
        child: InkWell(
          borderRadius: const BorderRadius.all(Radius.circular(9)),
          onTap: () => onChanged(value),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: expand ? 1 : null,
                  overflow: expand ? TextOverflow.ellipsis : null,
                  style: _labelStyle.copyWith(
                    fontWeight: chosen ? FontWeight.w600 : FontWeight.w500,
                    color: chosen ? c.onAccentSoft : c.textSecondary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return expand ? Expanded(child: option) : option;
  }
}

/// The colour dots: system (a palette icon), then the six accents. Each dot
/// is touched over 48 dp, a little less on narrow screens.
class KitAccentChoice extends StatelessWidget {
  const KitAccentChoice({
    required this.selected,
    required this.onChanged,
    required this.names,
    super.key,
  });

  final Accent selected;
  final ValueChanged<Accent> onChanged;

  /// The accent's name for screen readers.
  final String Function(Accent) names;

  @override
  Widget build(BuildContext context) {
    final c = KitColors.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final size = (box.maxWidth / Accent.values.length).clamp(32.0, 48.0);
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final a in Accent.values)
              Semantics(
                label: names(a),
                selected: a == selected,
                inMutuallyExclusiveGroup: true,
                button: true,
                excludeSemantics: true,
                child: InkResponse(
                  onTap: () => onChanged(a),
                  radius: size / 2,
                  child: SizedBox.square(
                    dimension: size,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        if (a == selected)
                          Container(
                            width: size * 0.92,
                            height: size * 0.92,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: c.text, width: 2),
                            ),
                          ),
                        if (a == Accent.system)
                          Container(
                            width: size * 0.68,
                            height: size * 0.68,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: c.textMuted,
                                width: 1.5,
                              ),
                            ),
                            child: Icon(
                              Icons.palette_outlined,
                              size: size * 0.4,
                              color: c.textSecondary,
                            ),
                          )
                        else
                          Container(
                            width: size * 0.68,
                            height: size * 0.68,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: fixedTints(a, dark: c.dark).accent,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// The small line at the very bottom of the settings: "App 1.2.3 · licence".
class KitVersionFooter extends StatelessWidget {
  const KitVersionFooter(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 24),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        color: KitColors.of(context).textSecondary,
      ),
    ),
  );
}

/// Width of the label column in a card of rows such as From, To, Subject:
/// enough for the longest of [labels] as the phone will draw it, whatever
/// the language and the text size, plus a gap before the value.
double kitLabelColumnWidth(BuildContext context, List<String> labels) {
  final style = Theme.of(context).textTheme.bodyMedium;
  final scaler = MediaQuery.textScalerOf(context);
  var widest = 0.0;
  for (final label in labels) {
    final painter = TextPainter(
      text: TextSpan(text: label, style: style),
      textDirection: Directionality.of(context),
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    if (painter.width > widest) widest = painter.width;
    painter.dispose();
  }
  return math.max(56, widest + 16);
}

/// An empty list: an icon in a soft round, a title, a sentence and, when
/// there is a next step, one button for it.
class KitEmptyState extends StatelessWidget {
  const KitEmptyState({
    required this.icon,
    required this.title,
    this.body,
    this.action,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? body;

  /// The button's icon, label and what it does.
  final (IconData, String, VoidCallback)? action;

  @override
  Widget build(BuildContext context) {
    final kit = KitColors.of(context);
    final text = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: kit.accentSoft,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 40, color: kit.onAccentSoft),
            ),
            const SizedBox(height: 22),
            Text(
              title,
              textAlign: TextAlign.center,
              style: text.titleLarge?.copyWith(color: kit.text),
            ),
            if (body != null) ...[
              const SizedBox(height: 10),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: Text(
                  body!,
                  textAlign: TextAlign.center,
                  style: text.bodyLarge?.copyWith(color: kit.textSecondary),
                ),
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: 26),
              SizedBox(
                height: 52,
                child: FilledButton.icon(
                  onPressed: action!.$3,
                  icon: Icon(action!.$1),
                  label: Text(action!.$2),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// How wide [text] is drawn on one line, with the phone's text size.
double kitTextWidth(BuildContext context, String text, TextStyle? style) {
  if (text.isEmpty) return 0;
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}
