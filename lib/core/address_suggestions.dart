// MailGyver - a fork of Manymail.
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

/// Where a suggested address comes from.
enum SuggestionSource {
  /// An address this app already sent to.
  history,

  /// The phone's contacts, read only with the user's permission.
  contacts,
}

/// An address offered while typing in "To".
class AddressSuggestion {
  const AddressSuggestion({
    required this.address,
    required this.source,
    this.name,
    this.lastSent,
  });

  final String address;
  final SuggestionSource source;

  /// The contact's name, when it comes from the contacts.
  final String? name;

  /// When it was last sent to, when it comes from the history.
  final DateTime? lastSent;
}

/// Keeps the [candidates] that match [query], best first.
///
/// A match at the start of the address, of its domain or of a word of the
/// name comes before a match in the middle; otherwise the order given (most
/// recent first) is kept. Addresses in [exclude] are already in the field.
List<AddressSuggestion> matchSuggestions(
  String query,
  Iterable<AddressSuggestion> candidates, {
  Iterable<String> exclude = const [],
  int limit = 4,
}) {
  final term = query.trim().toLowerCase();
  if (term.isEmpty) return const [];
  final taken = {for (final a in exclude) a.toLowerCase()};

  final early = <AddressSuggestion>[];
  final late = <AddressSuggestion>[];
  for (final candidate in candidates) {
    final address = candidate.address.toLowerCase();
    if (taken.contains(address)) continue;
    final name = candidate.name?.toLowerCase() ?? '';
    if (!address.contains(term) && !name.contains(term)) continue;

    final starts =
        address.startsWith(term) ||
        address.contains('@$term') ||
        name.startsWith(term) ||
        name.contains(' $term');
    (starts ? early : late).add(candidate);
  }
  return [...early, ...late].take(limit).toList();
}

/// The parts of [text] around the first match of [query], for highlighting:
/// (before, match, after). The match is empty when there is none.
(String, String, String) splitOnMatch(String text, String query) {
  final term = query.trim().toLowerCase();
  final at = term.isEmpty ? -1 : text.toLowerCase().indexOf(term);
  if (at < 0) return (text, '', '');
  return (
    text.substring(0, at),
    text.substring(at, at + term.length),
    text.substring(at + term.length),
  );
}
