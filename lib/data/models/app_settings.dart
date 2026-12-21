// MailGyver - a fork of Manymail.
// Copyright (C) 2026 Bunny Pranav
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import '../../kit/kit_colors.dart';

/// Application-wide preferences.
///
/// Stored as a single row; defaults here match the column defaults in
/// `tables.dart`.
class AppSettings {
  const AppSettings({
    this.defaultDomainId,
    this.defaultPresetId,
    this.biometricLockEnabled = false,
    this.attachmentWarnBytes = defaultAttachmentWarnBytes,
    this.sentLogRetentionDays = 0,
    this.composeHtmlByDefault = true,
    this.keepSentAttachments = false,
    this.defaultSignature,
    this.theme = ThemeChoice.system,
    this.accent = Accent.system,
    this.language = AppLanguage.system,
    this.contactSuggestions = ContactSuggestions.ask,
  });

  /// 20 MB — below the limit most providers enforce.
  static const int defaultAttachmentWarnBytes = 20 * 1024 * 1024;

  /// Preselected in the composer. Null falls back to the domain marked
  /// default, then to the first one configured.
  final int? defaultDomainId;
  final int? defaultPresetId;

  /// Require biometrics or the device credential to open the app.
  final bool biometricLockEnabled;

  /// Warn once attachments total more than this.
  final int attachmentWarnBytes;

  /// Days of sent history to keep. 0 keeps everything.
  final int sentLogRetentionDays;

  /// Whether a new message starts in rich or plain mode.
  final bool composeHtmlByDefault;

  /// Keep attachment files after sending, not just their names and sizes.
  final bool keepSentAttachments;

  /// Appended to a new message, and freely editable there. An identity preset
  /// can override it.
  final String? defaultSignature;

  /// Appearance and language. They belong to this phone, so a configuration
  /// export leaves them out.
  final ThemeChoice theme;
  final Accent accent;
  final AppLanguage language;

  /// Whether typing in "To" also searches the phone's contacts.
  final ContactSuggestions contactSuggestions;

  bool get keepSentForever => sentLogRetentionDays <= 0;

  AppSettings copyWith({
    Object? defaultDomainId = _unset,
    Object? defaultPresetId = _unset,
    bool? biometricLockEnabled,
    int? attachmentWarnBytes,
    int? sentLogRetentionDays,
    bool? composeHtmlByDefault,
    bool? keepSentAttachments,
    Object? defaultSignature = _unset,
    ThemeChoice? theme,
    Accent? accent,
    AppLanguage? language,
    ContactSuggestions? contactSuggestions,
  }) => AppSettings(
    defaultDomainId: defaultDomainId == _unset
        ? this.defaultDomainId
        : defaultDomainId as int?,
    defaultPresetId: defaultPresetId == _unset
        ? this.defaultPresetId
        : defaultPresetId as int?,
    biometricLockEnabled: biometricLockEnabled ?? this.biometricLockEnabled,
    attachmentWarnBytes: attachmentWarnBytes ?? this.attachmentWarnBytes,
    sentLogRetentionDays: sentLogRetentionDays ?? this.sentLogRetentionDays,
    composeHtmlByDefault: composeHtmlByDefault ?? this.composeHtmlByDefault,
    keepSentAttachments: keepSentAttachments ?? this.keepSentAttachments,
    defaultSignature: defaultSignature == _unset
        ? this.defaultSignature
        : defaultSignature as String?,
    theme: theme ?? this.theme,
    accent: accent ?? this.accent,
    language: language ?? this.language,
    contactSuggestions: contactSuggestions ?? this.contactSuggestions,
  );
}

const Object _unset = Object();

/// Whether the contacts help with typing addresses.
enum ContactSuggestions {
  /// Not decided yet: the composer offers it once.
  ask('ask'),

  /// Allowed: matching contacts appear under "To".
  on('on'),

  /// Declined or turned off in Settings.
  off('off');

  const ContactSuggestions(this.key);

  final String key;

  static ContactSuggestions fromKey(String key) =>
      values.where((v) => v.key == key).firstOrNull ?? ask;
}
