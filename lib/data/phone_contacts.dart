// MailGyver - a fork of Manymail.
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import 'dart:io';

import 'package:flutter/services.dart';

import '../core/address_suggestions.dart';

/// The phone's contacts, through the app's own Android code.
///
/// Off Android, or when anything goes wrong, every call quietly answers
/// "nothing": contacts are a help for typing, never something a send needs.
class PhoneContacts {
  const PhoneContacts();

  static const _channel = MethodChannel('mailgyver/contacts');

  bool get _available => Platform.isAndroid;

  /// Opens the system picker. Needs no permission. Null when cancelled.
  Future<AddressSuggestion?> pick() async {
    if (!_available) return null;
    try {
      final picked = await _channel.invokeMapMethod<String, String?>('pick');
      final address = picked?['address']?.trim();
      if (address == null || address.isEmpty) return null;
      return AddressSuggestion(
        address: address,
        name: picked?['name'],
        source: SuggestionSource.contacts,
      );
    } on PlatformException {
      return null;
    }
  }

  /// Whether the user already allowed reading the contacts.
  Future<bool> allowed() async {
    if (!_available) return false;
    try {
      return await _channel.invokeMethod<bool>('allowed') ?? false;
    } on PlatformException {
      return false;
    }
  }

  /// Shows Android's permission prompt. True when allowed.
  Future<bool> allow() async {
    if (!_available) return false;
    try {
      return await _channel.invokeMethod<bool>('allow') ?? false;
    } on PlatformException {
      return false;
    }
  }

  /// Contacts whose name or address matches [query]. Empty unless allowed.
  Future<List<AddressSuggestion>> search(String query) async {
    if (!_available || query.trim().isEmpty) return const [];
    try {
      final rows =
          await _channel.invokeListMethod<Map<Object?, Object?>>('search', {
            'query': query,
          }) ??
          const [];
      return [
        for (final row in rows)
          if (row['address'] case final String address)
            AddressSuggestion(
              address: address,
              name: row['name'] as String?,
              source: SuggestionSource.contacts,
            ),
      ];
    } on PlatformException {
      return const [];
    }
  }
}
