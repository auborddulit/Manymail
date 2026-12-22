// MailGyver - a fork of Manymail.
// Copyright (C) 2026 Bunny Pranav
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../core/address_suggestions.dart';
import '../../../core/validation/rfc5322.dart';
import '../../../kit/kit_colors.dart';
import '../../../l10n/app_localizations.dart';

/// Chip-style recipient entry.
///
/// Comma, semicolon, space and Enter commit the current text as a chip; a
/// pasted list is split into several. Tapping a chip puts it back in the text
/// field for editing. Addresses that do not look valid are highlighted but
/// never rejected — as everywhere in this app, the server gets the final say.
class RecipientField extends StatefulWidget {
  const RecipientField({
    required this.label,
    required this.addresses,
    required this.onChanged,
    this.autofocus = false,
    this.trailing,
    this.suggest,
    this.pickContact,
    this.searchMore,
    this.prompt,
    this.inline = false,
    this.labelWidth = 56,
    super.key,
  });

  final String label;
  final List<String> addresses;
  final ValueChanged<List<String>> onChanged;
  final bool autofocus;

  /// Extra control shown beside the label, e.g. the Cc/Bcc toggle.
  final Widget? trailing;

  /// Offers addresses matching what is being typed, best first.
  final List<AddressSuggestion> Function(String query)? suggest;

  /// Opens the phone's contact picker; null when it is cancelled.
  final Future<AddressSuggestion?> Function()? pickContact;

  /// A slower search, such as the contacts, listed after [suggest].
  final Future<List<AddressSuggestion>> Function(String query)? searchMore;

  /// Shown above the suggestions while typing, such as the offer to use the
  /// contacts.
  final Widget? prompt;

  /// Drawn as one row of a card, with the label on its left.
  final bool inline;

  /// Width of the label column in [inline] mode, shared with the other rows.
  final double labelWidth;

  @override
  State<RecipientField> createState() => _RecipientFieldState();
}

class _RecipientFieldState extends State<RecipientField> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  /// The last answer of [RecipientField.searchMore], with its query.
  String _moreQuery = '';
  List<AddressSuggestion> _more = const [];
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_refresh);
    // Committing on blur means a half-typed address is not silently lost when
    // the user taps straight into the subject.
    _focusNode.addListener(() {
      if (!_focusNode.hasFocus) _commit(_controller.text);
      _refresh();
    });
  }

  @override
  void didUpdateWidget(RecipientField old) {
    super.didUpdateWidget(old);
    // Just allowed: search again what is already typed.
    if (old.prompt != null && widget.prompt == null) {
      _moreQuery = '';
      _searchMore();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
    _searchMore();
  }

  /// Asks [RecipientField.searchMore] once typing pauses, and keeps only the
  /// answer for what is in the field now.
  void _searchMore() {
    final search = widget.searchMore;
    final query = _controller.text.trim();
    if (search == null || query == _moreQuery) return;
    _debounce?.cancel();
    if (query.isEmpty) {
      _moreQuery = '';
      _more = const [];
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 150), () async {
      final found = await search(query);
      if (!mounted || _controller.text.trim() != query) return;
      setState(() {
        _moreQuery = query;
        _more = found;
      });
    });
  }

  /// Adds a suggestion in place of what was typed, and stays in the field
  /// for the next address.
  void _choose(AddressSuggestion suggestion) {
    _controller.clear();
    final next = [...widget.addresses];
    if (!next.contains(suggestion.address)) next.add(suggestion.address);
    widget.onChanged(next);
    _focusNode.requestFocus();
  }

  void _onChanged(String value) {
    // A trailing separator means "that address is finished".
    if (value.isEmpty) return;
    final last = value[value.length - 1];
    if (last == ',' || last == ';' || last == ' ' || last == '\n') {
      _commit(value.substring(0, value.length - 1));
      return;
    }
    // A paste can arrive as one change containing several addresses.
    if (value.contains(',') || value.contains(';') || value.contains('\n')) {
      _commit(value);
    }
  }

  void _commit(String value) {
    final parsed = splitAddressList(value);
    if (parsed.isEmpty) {
      if (value.trim().isEmpty) _controller.clear();
      return;
    }
    final next = [...widget.addresses];
    for (final address in parsed) {
      if (!next.contains(address)) next.add(address);
    }
    _controller.clear();
    widget.onChanged(next);
  }

  void _remove(String address) {
    widget.onChanged(
      widget.addresses.where((a) => a != address).toList(),
    );
  }

  /// Moves a chip back into the text field so it can be corrected.
  void _edit(String address) {
    _remove(address);
    _controller.text = address;
    _controller.selection = TextSelection.collapsed(offset: address.length);
    _focusNode.requestFocus();
  }

  /// Backspace on an empty field removes the last chip, as in every other
  /// recipient field people have used.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (event.logicalKey != LogicalKeyboardKey.backspace) {
      return KeyEventResult.ignored;
    }
    if (_controller.text.isNotEmpty || widget.addresses.isEmpty) {
      return KeyEventResult.ignored;
    }
    _edit(widget.addresses.last);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final l = AppLocalizations.of(context);
    final actions = <Widget>[
      if (widget.pickContact != null)
        IconButton(
          tooltip: l.pickContact,
          icon: const Icon(Icons.person_add_alt),
          onPressed: () async {
            final picked = await widget.pickContact!();
            if (picked != null && mounted) _choose(picked);
          },
        ),
      if (widget.trailing != null) widget.trailing!,
    ];
    // The text field is only as wide as its content, so without this the
    // only way to add a second address is to hit the narrow strip after
    // the last chip. Tapping anywhere in the row now focuses the field.
    final input = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (!_focusNode.hasFocus) _focusNode.requestFocus();
      },
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 44),
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Wrap(
          spacing: 6,
          runSpacing: 2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final address in widget.addresses)
              _Chip(
                address: address,
                valid: isPlausibleEmail(address),
                onTap: () => _edit(address),
                onRemove: () => _remove(address),
              ),
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 140),
              child: IntrinsicWidth(
                child: Focus(
                  onKeyEvent: _onKey,
                  child: TextField(
                    controller: _controller,
                    focusNode: _focusNode,
                    autofocus: widget.autofocus,
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    enableSuggestions: false,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      // Bare text among the chips, not a boxed field.
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 8,
                      ),
                      isDense: true,
                      hintText: widget.addresses.isEmpty
                          ? AppLocalizations.of(context).addressHint
                          : null,
                      hintStyle: TextStyle(color: scheme.outline),
                    ),
                    onChanged: _onChanged,
                    onSubmitted: _commit,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    final below = <Widget>[
      if (widget.prompt != null && _typing)
        TextFieldTapRegion(child: widget.prompt!),
      if (_suggestions().isNotEmpty)
        // Counts as part of the field, so tapping a suggestion does not
        // blur it and turn the half-typed text into a chip first.
        TextFieldTapRegion(
          child: _SuggestionList(
            query: _controller.text,
            suggestions: _suggestions(),
            onChoose: _choose,
          ),
        ),
    ];

    // With a large text the label and the buttons would leave the address a
    // few letters: they go on their own line above it instead.
    final stacked =
        widget.inline && MediaQuery.textScalerOf(context).scale(10) >= 15;
    if (stacked) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.label,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: KitColors.of(context).textMuted,
                    ),
                  ),
                ),
                ...actions,
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: input,
          ),
          if (below.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: below,
              ),
            ),
        ],
      );
    }

    if (widget.inline) {
      // A row of the composer's card: the label on the left, as for From
      // and Subject.
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 11),
                  child: SizedBox(
                    width: widget.labelWidth,
                    child: Text(
                      widget.label,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: KitColors.of(context).textMuted,
                      ),
                    ),
                  ),
                ),
                Expanded(child: input),
                ...actions,
              ],
            ),
          ),
          if (below.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: below,
              ),
            ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(widget.label, style: theme.textTheme.labelLarge),
            const Spacer(),
            ...actions,
          ],
        ),
        const SizedBox(height: 4),
        input,
        const Divider(height: 12),
        ...below,
      ],
    );
  }

  bool get _typing =>
      _focusNode.hasFocus && _controller.text.trim().isNotEmpty;

  List<AddressSuggestion> _suggestions() {
    if (!_typing) return const [];
    final first = widget.suggest?.call(_controller.text) ?? const [];
    final known = {
      for (final s in first) s.address.toLowerCase(),
      for (final a in widget.addresses) a.toLowerCase(),
    };
    final more = _moreQuery == _controller.text.trim()
        ? _more.where((s) => known.add(s.address.toLowerCase())).take(4)
        : const <AddressSuggestion>[];
    return [...first, ...more];
  }
}

/// The matches under the field, grouped by where they come from.
class _SuggestionList extends StatelessWidget {
  const _SuggestionList({
    required this.query,
    required this.suggestions,
    required this.onChoose,
  });

  final String query;
  final List<AddressSuggestion> suggestions;
  final ValueChanged<AddressSuggestion> onChoose;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final kit = KitColors.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();

    Widget header(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 4),
      child: Text(
        text.toUpperCase(),
        style: theme.textTheme.labelSmall?.copyWith(
          color: kit.textMuted,
          letterSpacing: 0.8,
        ),
      ),
    );

    final children = <Widget>[];
    SuggestionSource? group;
    for (final suggestion in suggestions) {
      if (suggestion.source != group) {
        group = suggestion.source;
        children.add(
          header(
            group == SuggestionSource.history
                ? l.suggestUsed
                : l.suggestContacts,
          ),
        );
      }
      final when = suggestion.lastSent;
      children.add(
        _SuggestionRow(
          query: query,
          suggestion: suggestion,
          subtitle: suggestion.name != null
              ? suggestion.address
              : when == null
              ? null
              : l.lastSentOn(DateFormat.MMMMd(locale).format(when)),
          onTap: () => onChoose(suggestion),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
      decoration: BoxDecoration(
        color: kit.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

class _SuggestionRow extends StatelessWidget {
  const _SuggestionRow({
    required this.query,
    required this.suggestion,
    required this.subtitle,
    required this.onTap,
  });

  final String query;
  final AddressSuggestion suggestion;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final kit = KitColors.of(context);
    final theme = Theme.of(context);
    final title = suggestion.name ?? suggestion.address;
    final (before, match, after) = splitOnMatch(title, query);

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: kit.accentSoft,
              foregroundColor: kit.onAccentSoft,
              child: Text(
                _initials(title),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: before),
                        TextSpan(
                          text: match,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        TextSpan(text: after),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyLarge?.copyWith(color: kit.text),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: kit.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// "Léa Letellier" → "LL", "lettre@…" → "L".
  static String _initials(String text) {
    final words = text
        .split(RegExp(r'[\s@.]+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return '?';
    final isName = !text.contains('@');
    final letters = isName && words.length > 1
        ? '${words.first[0]}${words.last[0]}'
        : words.first[0];
    return letters.toUpperCase();
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.address,
    required this.valid,
    required this.onTap,
    required this.onRemove,
  });

  final String address;
  final bool valid;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InputChip(
      label: Text(address),
      onPressed: onTap,
      onDeleted: onRemove,
      visualDensity: VisualDensity.compact,
      backgroundColor: valid ? null : scheme.errorContainer,
      side: valid ? null : BorderSide(color: scheme.error),
      labelStyle: valid ? null : TextStyle(color: scheme.onErrorContainer),
      tooltip: valid ? null : AppLocalizations.of(context).addressInvalid,
    );
  }
}
