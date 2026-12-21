// MailGyver - a fork of Manymail.
// Copyright (C) 2026 Bunny Pranav
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/licensing.dart';
import '../../data/models/app_settings.dart';
import '../../data/models/mail_domain.dart';
import '../../kit/kit_colors.dart';
import '../../kit/kit_widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../routing/app_router.dart';
import 'export_import/config_crypto.dart';
import 'export_import/config_export.dart';

/// The settings, in the kit's order: the app's own, then appearance,
/// language, my data, and the app.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final settingsAsync = ref.watch(settingsProvider);
    final domains = ref.watch(domainsProvider).value ?? const <MailDomain>[];
    final repository = ref.read(settingsRepositoryProvider);

    return Scaffold(
      appBar: KitSecondaryHeader(title: l.settings),
      body: settingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(l.problemDamaged)),
        data: (settings) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            KitSectionTitle(l.sectionSending),
            KitCard(
              children: [
                KitRow(
                  title: l.sendingDomains,
                  subtitle: l.sendingDomainsHelp,
                  value: domains.isEmpty ? null : '${domains.length}',
                  chevron: true,
                  onTap: () => context.push(Routes.domains),
                ),
                const KitDivider(),
                KitRow(
                  title: l.defaultDomain,
                  value: _defaultDomainLabel(l, domains),
                  chevron: domains.isNotEmpty,
                  onTap: () => _chooseDefaultDomain(context, ref, domains),
                ),
                const KitDivider(),
                KitRow(
                  title: l.signature,
                  subtitle: settings.defaultSignature?.isNotEmpty ?? false
                      ? settings.defaultSignature!.split('\n').first
                      : l.signatureHelp,
                  chevron: true,
                  onTap: () => _editSignature(context, ref, settings),
                ),
                const KitDivider(),
                KitRow(
                  title: l.startRich,
                  subtitle: settings.composeHtmlByDefault
                      ? null
                      : l.startRichHelp,
                  switchValue: settings.composeHtmlByDefault,
                  onSwitch: (value) => repository.update(
                    (s) => s.copyWith(composeHtmlByDefault: value),
                  ),
                ),
                const KitDivider(),
                KitRow(
                  title: l.suggestContactsSetting,
                  subtitle: l.suggestContactsSettingHelp,
                  switchValue:
                      settings.contactSuggestions == ContactSuggestions.on,
                  onSwitch: (value) async {
                    if (!value) {
                      await repository.update(
                        (s) => s.copyWith(
                          contactSuggestions: ContactSuggestions.off,
                        ),
                      );
                      return;
                    }
                    final messenger = ScaffoldMessenger.of(context);
                    final allowed = await turnOnContactSuggestions(
                      ref.read(phoneContactsProvider),
                      repository,
                    );
                    if (!allowed) {
                      messenger.showSnackBar(
                        SnackBar(content: Text(l.contactsDenied)),
                      );
                    }
                  },
                ),
                const KitDivider(),
                KitRow(
                  title: l.warnAbove,
                  value: l.megabytes(settings.attachmentWarnBytes ~/ _mb),
                  chevron: true,
                  onTap: () => _chooseThreshold(context, ref),
                ),
              ],
            ),

            KitSectionTitle(l.sectionHistory),
            KitCard(
              children: [
                KitRow(
                  title: l.keepSent,
                  value: _retentionLabel(l, settings.sentLogRetentionDays),
                  chevron: true,
                  onTap: () => _chooseRetention(context, ref),
                ),
                const KitDivider(),
                KitRow(
                  title: l.keepAttachments,
                  subtitle: l.keepAttachmentsHelp,
                  switchValue: settings.keepSentAttachments,
                  onSwitch: (value) => repository.update(
                    (s) => s.copyWith(keepSentAttachments: value),
                  ),
                ),
              ],
            ),

            KitSectionTitle(l.sectionSecurity),
            KitCard(
              children: [
                KitRow(
                  title: l.lockApp,
                  subtitle: l.lockAppHelp,
                  switchValue: settings.biometricLockEnabled,
                  onSwitch: (value) => repository.update(
                    (s) => s.copyWith(biometricLockEnabled: value),
                  ),
                ),
              ],
            ),

            KitSectionTitle(l.sectionAppearance),
            _Appearance(settings: settings),

            KitSectionTitle(l.sectionLanguage),
            KitCard(
              padding: const EdgeInsets.all(12),
              children: [
                KitSegmented<AppLanguage>(
                  options: [
                    (AppLanguage.system, l.languageSystem),
                    (AppLanguage.french, l.languageFrench),
                    (AppLanguage.english, l.languageEnglish),
                  ],
                  selected: settings.language,
                  onChanged: (value) =>
                      repository.update((s) => s.copyWith(language: value)),
                ),
              ],
            ),

            KitSectionTitle(l.sectionMyData),
            KitCard(
              children: [
                KitRow(
                  title: l.backup,
                  subtitle: l.backupHelp,
                  chevron: true,
                  onTap: () => _exportEncrypted(context, ref),
                ),
                const KitDivider(),
                KitRow(
                  title: l.backupPlain,
                  subtitle: l.backupPlainHelp,
                  chevron: true,
                  onTap: () => _exportPlain(context, ref),
                ),
                const KitDivider(),
                KitRow(
                  title: l.restore,
                  subtitle: l.restoreHelp,
                  chevron: true,
                  onTap: () => _import(context, ref),
                ),
              ],
            ),

            KitSectionTitle(l.sectionTheApp),
            KitCard(
              children: [
                KitRow(
                  title: l.about,
                  chevron: true,
                  onTap: () => context.push(Routes.about),
                ),
              ],
            ),

            KitVersionFooter(l.versionFooter(Licensing.version)),
          ],
        ),
      ),
    );
  }

  static const int _mb = 1024 * 1024;

  String _defaultDomainLabel(AppLocalizations l, List<MailDomain> domains) {
    if (domains.isEmpty) return l.defaultDomainNone;
    final marked = domains.where((d) => d.isDefault).firstOrNull;
    return marked == null
        ? l.defaultDomainFirst(domains.first.domain)
        : marked.domain;
  }

  String _retentionLabel(AppLocalizations l, int days) => switch (days) {
    <= 0 => l.keepForever,
    365 => l.keepOneYear,
    _ => l.keepDays(days),
  };

  Future<void> _chooseDefaultDomain(
    BuildContext context,
    WidgetRef ref,
    List<MailDomain> domains,
  ) async {
    if (domains.isEmpty) return;
    final chosen = await showDialog<MailDomain>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(AppLocalizations.of(context).defaultDomain),
        children: [
          for (final domain in domains)
            SimpleDialogOption(
              onPressed: () => Navigator.of(context).pop(domain),
              child: Text('${domain.label} · @${domain.domain}'),
            ),
        ],
      ),
    );
    if (chosen == null) return;
    await ref.read(domainRepositoryProvider).setDefault(chosen.id);
  }

  Future<void> _editSignature(
    BuildContext context,
    WidgetRef ref,
    AppSettings settings,
  ) async {
    final l = AppLocalizations.of(context);
    final controller = TextEditingController(
      text: settings.defaultSignature ?? '',
    );
    final saved = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.signature),
        content: TextField(
          controller: controller,
          maxLines: 6,
          decoration: InputDecoration(
            hintText: '—\nCamille',
            helperText: l.signatureDialogHelp,
            helperMaxLines: 2,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: Text(l.save),
          ),
        ],
      ),
    );
    controller.dispose();
    if (saved == null) return;
    await ref.read(settingsRepositoryProvider).update(
      (s) => s.copyWith(defaultSignature: saved.trim().isEmpty ? null : saved),
    );
  }

  Future<void> _chooseThreshold(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    const options = [5, 10, 20, 25, 50];
    final chosen = await showDialog<int>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(l.warnAbove),
        children: [
          for (final mb in options)
            SimpleDialogOption(
              onPressed: () => Navigator.of(context).pop(mb),
              child: Text(l.megabytes(mb)),
            ),
        ],
      ),
    );
    if (chosen == null) return;
    await ref.read(settingsRepositoryProvider).update(
      (s) => s.copyWith(attachmentWarnBytes: chosen * _mb),
    );
  }

  Future<void> _chooseRetention(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    const options = [0, 30, 90, 365];
    final chosen = await showDialog<int>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(l.keepSent),
        children: [
          for (final days in options)
            SimpleDialogOption(
              onPressed: () => Navigator.of(context).pop(days),
              child: Text(_retentionLabel(l, days)),
            ),
        ],
      ),
    );
    if (chosen == null) return;

    await ref
        .read(settingsRepositoryProvider)
        .update((s) => s.copyWith(sentLogRetentionDays: chosen));
    // Apply the new limit immediately rather than at some unclear later point.
    final pruned = await ref
        .read(messageRepositoryProvider)
        .pruneSentOlderThan(chosen);
    if (context.mounted && pruned > 0) _banner(context, l.prunedBanner(pruned));
  }

  // ------------------------------------------------------------ export

  Future<void> _exportEncrypted(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final passphrase = await _askForPassphrase(
      context,
      title: l.passphraseChooseTitle,
      message: l.passphraseChooseMessage,
      confirm: true,
    );
    if (passphrase == null || !context.mounted) return;

    _banner(context, l.encrypting);
    try {
      final contents = await ConfigExport(
        domains: ref.read(domainRepositoryProvider),
        settings: ref.read(settingsRepositoryProvider),
      ).encryptedFile(passphrase);

      if (!context.mounted) return;
      final uri = await _save(
        context,
        contents,
        'mailgyver-config',
        '.mmconfig.json',
      );
      if (!context.mounted) return;
      if (uri == null) {
        _banner(context, l.backupCancelled);
        return;
      }
      _showWrittenTo(context, uri, encrypted: true);
    } catch (_) {
      if (context.mounted) _banner(context, l.backupFailed);
    }
  }

  Future<void> _exportPlain(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.plainConfirmTitle),
        content: Text(l.plainConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l.plainConfirmButton),
          ),
        ],
      ),
    );
    if (!(confirmed ?? false) || !context.mounted) return;

    try {
      final contents = await ConfigExport(
        domains: ref.read(domainRepositoryProvider),
        settings: ref.read(settingsRepositoryProvider),
      ).plainFile();

      if (!context.mounted) return;
      final uri = await _save(
        context,
        contents,
        'mailgyver-config-plain',
        '.json',
      );
      if (!context.mounted) return;
      if (uri == null) {
        _banner(context, l.backupCancelled);
        return;
      }
      _showWrittenTo(context, uri, encrypted: false);
    } catch (_) {
      if (context.mounted) _banner(context, l.backupFailed);
    }
  }

  /// The Downloads folder, as the Storage Access Framework addresses it.
  ///
  /// Used as the save sheet's starting point. Honoured on Android 8 and above;
  /// older versions simply open wherever they last were.
  static const String _downloadsUri =
      'content://com.android.externalstorage.documents/document/primary%3ADownload';

  /// Saves an export through the system save sheet, starting in Downloads.
  ///
  /// Exports used to be written to the app's private documents directory,
  /// where nothing else on the device could reach them — which made a backup
  /// you could not actually retrieve.
  ///
  /// The sheet is used rather than writing straight into `/Download` because
  /// doing that needs `WRITE_EXTERNAL_STORAGE` on API 28 and below, or a
  /// MediaStore insert through a platform channel above it. MailGyver ships no
  /// runtime permission prompts at all, and a backup file is not worth being
  /// the first. The sheet costs one tap and shows the user exactly where the
  /// file landed.
  ///
  /// Returns the saved file's URI, or null if the user backed out.
  Future<Uri?> _save(
    BuildContext context,
    String contents,
    String baseName,
    String extension,
  ) {
    final now = DateTime.now();
    String two(int value) => value.toString().padLeft(2, '0');
    final stamp = '${now.year}${two(now.month)}${two(now.day)}'
        '-${two(now.hour)}${two(now.minute)}';

    return FilePicker.saveFile(
      fileName: '$baseName-$stamp$extension',
      bytes: Uint8List.fromList(utf8.encode(contents)),
      mimeType: 'application/json',
      dialogTitle: AppLocalizations.of(context).saveSheetTitle,
      initialDirectory: _downloadsUri,
    );
  }

  /// Turns what the save sheet hands back into something a person can act on.
  ///
  /// Android returns only the document URI's *path*, not a full `content://`
  /// URI — `/document/primary:Download/mailgyver-config-….json`. Everything
  /// after the storage volume's colon is the path the user can navigate to,
  /// so that is what gets shown: `Download/mailgyver-config-….json`.
  String _readableLocation(Uri uri) {
    if (uri.scheme == 'file') return uri.toFilePath();

    final path = Uri.decodeFull(uri.hasScheme ? uri.path : uri.toString());
    final colon = path.indexOf(':');
    if (colon >= 0 && colon < path.length - 1) return path.substring(colon + 1);

    // Providers with opaque document ids, Drive among them, have nothing
    // useful to strip. Show what we were given rather than inventing a path.
    return path;
  }

  void _showWrittenTo(
    BuildContext context,
    Uri uri, {
    required bool encrypted,
  }) {
    final l = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.savedTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!encrypted)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(l.savedPlainNote),
              ),
            SelectableText(
              _readableLocation(uri),
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l.close),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------ import

  String _problem(AppLocalizations l, ConfigCryptoException error) =>
      switch (error.problem) {
        ConfigProblem.notMailGyver => l.problemNotMailGyver,
        ConfigProblem.wrongPassphrase => l.problemWrongPassphrase,
        ConfigProblem.needsPassphrase ||
        ConfigProblem.damaged => l.problemDamaged,
      };

  Future<void> _import(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final picked = await FilePicker.pickFile(dialogTitle: l.restore);
    final path = picked?.path;
    if (path == null || !context.mounted) return;

    final String contents;
    try {
      contents = await File(path).readAsString();
    } on Exception {
      if (context.mounted) _banner(context, l.problemNotMailGyver);
      return;
    }
    final importer = ConfigImport(
      domains: ref.read(domainRepositoryProvider),
      settings: ref.read(settingsRepositoryProvider),
    );

    ImportPreview preview;
    try {
      preview = await importer.preview(fileContents: contents);
    } on ConfigCryptoException catch (error) {
      // An encrypted file needs its passphrase before it can be read at all.
      if (error.problem != ConfigProblem.needsPassphrase) {
        if (context.mounted) _banner(context, _problem(l, error));
        return;
      }
      if (!context.mounted) return;
      final passphrase = await _askForPassphrase(
        context,
        title: l.passphrase,
        message: l.passphraseAskMessage,
        confirm: false,
      );
      if (passphrase == null || !context.mounted) return;
      try {
        preview = await importer.preview(
          fileContents: contents,
          passphrase: passphrase,
        );
      } on ConfigCryptoException catch (error) {
        if (context.mounted) _banner(context, _problem(l, error));
        return;
      }
    }

    if (!context.mounted) return;
    final mode = await showDialog<ImportMode>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.restoreTitle(preview.domains.length)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!preview.hasPasswords)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(l.restoreNoPasswords),
              ),
            for (final mode in ImportMode.values)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(switch (mode) {
                  ImportMode.merge => l.restoreMerge,
                  ImportMode.replace => l.restoreReplace,
                }),
                subtitle: Text(switch (mode) {
                  ImportMode.merge => l.restoreMergeHelp,
                  ImportMode.replace => l.restoreReplaceHelp,
                }),
                onTap: () => Navigator.of(context).pop(mode),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l.cancel),
          ),
        ],
      ),
    );
    if (mode == null) return;

    try {
      final count = await importer.apply(preview, mode);
      if (context.mounted) _banner(context, l.restoredBanner(count));
    } on Exception {
      if (context.mounted) _banner(context, l.problemDamaged);
    }
  }

  /// Asks for a passphrase, optionally twice so a typo cannot lock a backup.
  Future<String?> _askForPassphrase(
    BuildContext context, {
    required String title,
    required String message,
    required bool confirm,
  }) async {
    final l = AppLocalizations.of(context);
    final first = TextEditingController();
    final second = TextEditingController();
    // Declared outside the builder: a value set inside it would be reset on
    // every rebuild, so the message would never appear.
    String? error;

    final result = await showDialog<String>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Text(title),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(message),
                const SizedBox(height: 12),
                TextField(
                  controller: first,
                  obscureText: true,
                  autofocus: true,
                  decoration: InputDecoration(labelText: l.passphrase),
                ),
                if (confirm) ...[
                  const SizedBox(height: 8),
                  TextField(
                    controller: second,
                    obscureText: true,
                    decoration: InputDecoration(labelText: l.passphraseRepeat),
                  ),
                ],
                if (error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l.cancel),
              ),
              FilledButton(
                onPressed: () {
                  if (first.text.isEmpty) {
                    setState(() => error = l.passphraseEmpty);
                    return;
                  }
                  if (confirm && first.text != second.text) {
                    setState(() => error = l.passphraseMismatch);
                    return;
                  }
                  Navigator.of(context).pop(first.text);
                },
                child: Text(l.continueLabel),
              ),
            ],
          );
        },
      ),
    );
    first.dispose();
    second.dispose();
    return result;
  }

  /// The banner at the bottom of the screen: the kit's way to say what just
  /// happened.
  void _banner(BuildContext context, String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }
}

/// Theme, then accent colour, both applied at once.
class _Appearance extends ConsumerWidget {
  const _Appearance({required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = KitColors.of(context);
    final repository = ref.read(settingsRepositoryProvider);
    final titleStyle = Theme.of(
      context,
    ).textTheme.titleMedium?.copyWith(color: c.text);
    final accentHelp = settings.accent != Accent.system
        ? accentName(l, settings.accent)
        : PhoneColour.of(context)
        ? l.accentHelpSystem
        : l.accentHelpNoSystem;

    return KitCard(
      padding: const EdgeInsets.all(16),
      children: [
        Text(l.theme, style: titleStyle),
        const SizedBox(height: 10),
        KitSegmented<ThemeChoice>(
          options: [
            (ThemeChoice.system, l.themeSystem),
            (ThemeChoice.light, l.themeLight),
            (ThemeChoice.dark, l.themeDark),
          ],
          selected: settings.theme,
          onChanged: (value) =>
              repository.update((s) => s.copyWith(theme: value)),
        ),
        const SizedBox(height: 8),
        KitHelp(l.themeHelp),
        const SizedBox(height: 20),
        Text(l.accent, style: titleStyle),
        const SizedBox(height: 8),
        KitAccentChoice(
          selected: settings.accent,
          names: (a) => accentName(l, a),
          onChanged: (value) =>
              repository.update((s) => s.copyWith(accent: value)),
        ),
        const SizedBox(height: 8),
        KitHelp(accentHelp),
      ],
    );
  }
}

/// An accent's name in the app's language.
String accentName(AppLocalizations l, Accent accent) => switch (accent) {
  Accent.system => l.accentSystem,
  Accent.teal => l.accentTeal,
  Accent.blue => l.accentBlue,
  Accent.plum => l.accentPlum,
  Accent.copper => l.accentCopper,
  Accent.ochre => l.accentOchre,
  Accent.green => l.accentGreen,
};
