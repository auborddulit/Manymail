// MailGyver - a fork of Manymail.
// Copyright (C) 2026 Bunny Pranav
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/validation/rfc5322.dart';
import '../../data/models/enums.dart';
import '../../data/models/mail_domain.dart';
import '../../data/repositories/domain_repository.dart';
import '../../kit/kit_colors.dart';
import '../../kit/kit_widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/labels.dart';
import '../../providers.dart';
import '../../routing/app_router.dart';
import '../../smtp/smtp_config.dart';
import 'domain_actions.dart';
import 'save_test_sheet.dart';

/// Creates or edits a domain.
///
/// One button, "Save and test": the settings are tried as typed, and saved
/// once the connection works, or if the user asks to save them anyway.
class DomainEditorScreen extends ConsumerStatefulWidget {
  const DomainEditorScreen({super.key, this.domainId});

  /// Null when creating a new domain.
  final int? domainId;

  @override
  ConsumerState<DomainEditorScreen> createState() => _DomainEditorScreenState();
}

class _DomainEditorScreenState extends ConsumerState<DomainEditorScreen> {
  final _formKey = GlobalKey<FormState>();

  final _label = TextEditingController();
  final _domain = TextEditingController();
  final _host = TextEditingController();
  final _port = TextEditingController();
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _defaultLocalPart = TextEditingController();
  final _defaultDisplayName = TextEditingController();
  final _defaultReplyTo = TextEditingController();
  final _timeout = TextEditingController(text: '30');

  SmtpSecurity _security = SmtpSecurity.starttls;
  SmtpAuthMode _authMode = SmtpAuthMode.auto;
  bool _allowInsecureCertificate = false;
  bool _isDefault = false;

  /// True once the user edits the port themselves, after which changing the
  /// security mode no longer overwrites it.
  bool _portTouched = false;

  /// Existing domain being edited, once loaded.
  MailDomain? _existing;
  bool _loading = true;

  /// Whether the password field should be written on save. Set when the user
  /// types in it, so an untouched field leaves the stored secret alone.
  bool _passwordChanged = false;

  bool get _isNew => widget.domainId == null;

  @override
  void initState() {
    super.initState();
    _port.text = _security.defaultPort.toString();
    _password.addListener(() {
      if (!_passwordChanged) setState(() => _passwordChanged = true);
    });
    _load();
  }

  Future<void> _load() async {
    if (_isNew) {
      setState(() => _loading = false);
      return;
    }
    final domain = await ref
        .read(domainRepositoryProvider)
        .getById(widget.domainId!);
    if (!mounted) return;
    if (domain == null) {
      setState(() => _loading = false);
      return;
    }
    setState(() {
      _existing = domain;
      _label.text = domain.label;
      _domain.text = domain.domain;
      _host.text = domain.host;
      _port.text = domain.port.toString();
      _username.text = domain.username;
      _defaultLocalPart.text = domain.defaultLocalPart ?? '';
      _defaultDisplayName.text = domain.defaultDisplayName ?? '';
      _defaultReplyTo.text = domain.defaultReplyTo ?? '';
      _timeout.text = domain.timeoutSeconds.toString();
      _security = domain.security;
      _authMode = domain.authMode;
      _allowInsecureCertificate = domain.allowInsecureCertificate;
      _isDefault = domain.isDefault;
      _portTouched = domain.port != domain.security.defaultPort;
      _passwordChanged = false;
      _loading = false;
    });
  }

  @override
  void dispose() {
    for (final c in [
      _label,
      _domain,
      _host,
      _port,
      _username,
      _password,
      _defaultLocalPart,
      _defaultDisplayName,
      _defaultReplyTo,
      _timeout,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _onSecurityChanged(SmtpSecurity value) {
    setState(() {
      _security = value;
      // Auto-fill the conventional port unless the user has set their own.
      if (!_portTouched) _port.text = value.defaultPort.toString();
    });
  }

  DomainInput _buildInput() => DomainInput(
    label: _label.text.trim(),
    domain: _domain.text.trim(),
    host: _host.text.trim(),
    port: int.tryParse(_port.text.trim()) ?? _security.defaultPort,
    security: _security,
    authMode: _authMode,
    username: _username.text.trim(),
    allowInsecureCertificate: _allowInsecureCertificate,
    timeoutSeconds: int.tryParse(_timeout.text.trim()) ?? 30,
    defaultLocalPart: _nullIfBlank(_defaultLocalPart.text),
    defaultDisplayName: _nullIfBlank(_defaultDisplayName.text),
    defaultReplyTo: _nullIfBlank(_defaultReplyTo.text),
    isDefault: _isDefault,
  );

  String? _nullIfBlank(String value) =>
      value.trim().isEmpty ? null : value.trim();

  /// Writes the form to the database.
  Future<void> _persist() async {
    final repository = ref.read(domainRepositoryProvider);
    final input = _buildInput();
    if (_isNew) {
      await repository.create(input, password: _password.text);
    } else {
      await repository.update(
        widget.domainId!,
        input,
        changePassword: _passwordChanged,
        password: _password.text,
      );
    }
  }

  /// Tries the form's current values, then saves them if they work.
  Future<void> _saveAndTest() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();

    final input = _buildInput();
    final config = SmtpConfig(
      host: input.host,
      port: input.port,
      security: input.security,
      authMode: input.authMode,
      username: input.username,
      clientDomain: input.domain,
      allowInsecureCertificate: input.allowInsecureCertificate,
      timeout: Duration(seconds: input.timeoutSeconds),
    );
    // Use the typed password when it was entered, otherwise the stored one.
    var password = _password.text;
    if (!_passwordChanged && _existing != null) {
      password =
          await ref.read(domainRepositoryProvider).passwordFor(_existing!) ??
          '';
    }
    if (!mounted) return;
    final choice = await showSaveAndTestSheet(
      context: context,
      config: config,
      password: password,
      save: _persist,
    );
    if (choice == SaveTestChoice.saved && mounted) context.pop();
  }

  Future<void> _menu(String action) async {
    final existing = _existing;
    if (existing == null) return;
    switch (action) {
      case 'presets':
        await context.push(Routes.presets(existing.id));
      case 'delete':
        if (await confirmDeleteDomain(context, ref, existing) && mounted) {
          context.pop();
        }
    }
  }

  /// Edits a few fields in a sheet; they are kept only on "OK".
  Future<void> _editFields(
    String title,
    List<(TextEditingController, String, TextInputType)> fields,
  ) async {
    final l = AppLocalizations.of(context);
    final copies = [
      for (final (c, _, _) in fields) TextEditingController(text: c.text),
    ];
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            for (final (i, (_, label, type)) in fields.indexed) ...[
              const SizedBox(height: 14),
              TextField(
                controller: copies[i],
                autofocus: i == 0,
                keyboardType: type,
                autocorrect: false,
                decoration: InputDecoration(labelText: label),
              ),
            ],
            const SizedBox(height: 18),
            SizedBox(
              height: 56,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(l.ok),
              ),
            ),
          ],
        ),
      ),
    );
    if (ok ?? false) {
      setState(() {
        for (final (i, (c, _, _)) in fields.indexed) {
          c.text = copies[i].text;
        }
      });
    }
    for (final c in copies) {
      c.dispose();
    }
  }

  Future<void> _chooseAuthMode() async {
    final l = AppLocalizations.of(context);
    final chosen = await showModalBottomSheet<SmtpAuthMode>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: RadioGroup<SmtpAuthMode>(
          groupValue: _authMode,
          onChanged: (v) => Navigator.of(context).pop(v),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                child: Text(
                  l.authMethodChoose,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              for (final a in SmtpAuthMode.values)
                RadioListTile<SmtpAuthMode>(
                  value: a,
                  title: Text(l.authMode(a)),
                ),
            ],
          ),
        ),
      ),
    );
    if (chosen != null) setState(() => _authMode = chosen);
  }

  /// A field drawn straight on its card, with no box of its own.
  InputDecoration _bare(String label, {String? helper, String? prefix}) =>
      InputDecoration(
        labelText: label,
        helperText: helper,
        helperMaxLines: 3,
        prefixText: prefix,
        filled: false,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        errorBorder: InputBorder.none,
        focusedErrorBorder: InputBorder.none,
        contentPadding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      );

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    final l = AppLocalizations.of(context);
    final kit = KitColors.of(context);
    final sender = [
      _defaultLocalPart.text.trim(),
      _defaultDisplayName.text.trim(),
    ].where((t) => t.isNotEmpty).join(' · ');
    final replyTo = _defaultReplyTo.text.trim();
    final timeout = int.tryParse(_timeout.text.trim()) ?? 30;

    return Scaffold(
      appBar: KitSecondaryHeader(
        title: _isNew ? l.domainAdd : l.domainEdit,
        actions: [
          if (!_isNew)
            PopupMenuButton<String>(
              tooltip: l.domainActions,
              onSelected: _menu,
              itemBuilder: (context) => [
                PopupMenuItem(value: 'presets', child: Text(l.identities)),
                PopupMenuItem(
                  value: 'delete',
                  child: Text(l.delete, style: TextStyle(color: kit.error)),
                ),
              ],
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: SizedBox(
            height: 56,
            child: FilledButton(
              onPressed: _saveAndTest,
              child: Text(l.saveAndTest),
            ),
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            KitSectionTitle(l.sectionIdentity),
            KitCard(
              children: [
                TextFormField(
                  controller: _label,
                  decoration: _bare(l.domainLabel, helper: l.domainLabelHelp),
                  textInputAction: TextInputAction.next,
                  validator: (v) =>
                      (v ?? '').trim().isEmpty ? l.domainLabelMissing : null,
                ),
                const KitDivider(),
                TextFormField(
                  controller: _domain,
                  decoration: _bare(
                    l.domainField,
                    helper: l.domainFieldHelp,
                    prefix: '@',
                  ),
                  keyboardType: TextInputType.url,
                  autocorrect: false,
                  textInputAction: TextInputAction.next,
                  validator: (v) {
                    final value = (v ?? '').trim();
                    if (value.isEmpty) return l.domainMissing;
                    if (!isPlausibleDomain(value)) return l.domainInvalid;
                    return null;
                  },
                ),
              ],
            ),
            KitSectionTitle(l.sectionSmtpServer),
            KitCard(
              children: [
                TextFormField(
                  controller: _host,
                  decoration: _bare(l.host).copyWith(
                    hintText: 'smtp.exemple.fr',
                  ),
                  keyboardType: TextInputType.url,
                  autocorrect: false,
                  textInputAction: TextInputAction.next,
                  validator: (v) =>
                      (v ?? '').trim().isEmpty ? l.hostMissing : null,
                ),
                const KitDivider(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      KitHelp(l.securityField),
                      const SizedBox(height: 8),
                      KitSegmented<SmtpSecurity>(
                        options: [
                          (SmtpSecurity.starttls, l.securityShortStarttls),
                          (SmtpSecurity.implicitTls, l.securityShortTls),
                          (SmtpSecurity.none, l.securityShortNone),
                        ],
                        selected: _security,
                        onChanged: _onSecurityChanged,
                      ),
                      if (_security == SmtpSecurity.none) ...[
                        const SizedBox(height: 8),
                        Text(
                          l.unencryptedWarning,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: kit.error),
                        ),
                      ],
                    ],
                  ),
                ),
                const KitDivider(),
                TextFormField(
                  controller: _port,
                  decoration: _bare(
                    l.port,
                    helper: l.portHelp(
                      '${_security.defaultPort}',
                      l.security(_security),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (_) => _portTouched = true,
                  validator: (v) {
                    final port = int.tryParse((v ?? '').trim());
                    if (port == null || port < 1 || port > 65535) {
                      return l.portInvalid;
                    }
                    return null;
                  },
                ),
              ],
            ),
            KitSectionTitle(l.sectionAuthentication),
            KitCard(
              children: [
                KitRow(
                  title: l.authMethod,
                  value: l.authMode(_authMode),
                  chevron: true,
                  onTap: _chooseAuthMode,
                ),
                if (_authMode != SmtpAuthMode.none) ...[
                  const KitDivider(),
                  TextFormField(
                    controller: _username,
                    decoration: _bare(l.username),
                    autocorrect: false,
                    autofillHints: const [AutofillHints.username],
                    textInputAction: TextInputAction.next,
                  ),
                  const KitDivider(),
                  TextFormField(
                    controller: _password,
                    decoration: _bare(
                      l.password,
                      helper: _isNew
                          ? l.passwordHelpNew
                          : (_passwordChanged
                                ? l.passwordHelpReplace
                                : l.passwordHelpKeep),
                    ),
                    obscureText: true,
                    autocorrect: false,
                    enableSuggestions: false,
                  ),
                ],
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
              child: KitHelp(l.authHelp),
            ),
            KitSectionTitle(l.sectionDefaultChoice),
            KitCard(
              children: [
                KitRow(
                  title: l.domainIsDefault,
                  subtitle: l.domainIsDefaultHelp,
                  switchValue: _isDefault,
                  onSwitch: (v) => setState(() => _isDefault = v),
                ),
              ],
            ),
            KitSectionTitle(l.advanced),
            KitCard(
              children: [
                KitRow(
                  title: l.suggestedSender,
                  subtitle: sender.isEmpty ? l.nothingSet : sender,
                  chevron: true,
                  onTap: () => _editFields(l.suggestedSender, [
                    (_defaultLocalPart, l.defaultAlias, TextInputType.text),
                    (_defaultDisplayName, l.defaultDisplayName, TextInputType.name),
                  ]),
                ),
                const KitDivider(),
                KitRow(
                  title: l.replyToRow,
                  subtitle: replyTo.isEmpty ? l.nothingSet : replyTo,
                  chevron: true,
                  onTap: () => _editFields(l.replyToRow, [
                    (_defaultReplyTo, l.defaultReplyTo, TextInputType.emailAddress),
                  ]),
                ),
                const KitDivider(),
                KitRow(
                  title: l.timeoutRow,
                  subtitle: l.timeoutValue(timeout),
                  chevron: true,
                  onTap: () => _editFields(l.timeoutRow, [
                    (_timeout, l.timeoutSeconds, TextInputType.number),
                  ]),
                ),
                const KitDivider(),
                KitRow(
                  title: l.allowBadCertificates,
                  subtitle: _allowInsecureCertificate
                      ? l.allowBadCertificatesWarning
                      : l.allowBadCertificatesHelp,
                  switchValue: _allowInsecureCertificate,
                  onSwitch: (v) =>
                      setState(() => _allowInsecureCertificate = v),
                ),
              ],
            ),
            if (!_isNew)
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 14, 10, 0),
                child: KitHelp(l.domainMenuNote),
              ),
          ],
        ),
      ),
    );
  }
}
