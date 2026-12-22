// MailGyver - a fork of Manymail.
// Copyright (C) 2026 Bunny Pranav
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/address_suggestions.dart';
import '../../core/html_import.dart';
import '../../core/rich_text/body_converter.dart';
import '../../data/models/app_settings.dart';
import '../../data/models/mail_domain.dart';
import '../../data/models/message_attachment.dart';
import '../../data/models/outgoing_message.dart';
import '../../data/phone_contacts.dart';
import '../../data/repositories/message_repository.dart';
import '../../data/share_intake.dart';
import '../../kit/kit_colors.dart';
import '../../kit/kit_widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../routing/app_router.dart';
import 'html_preview_screen.dart';
import 'widgets/attachment_list.dart';
import 'widgets/contacts_prompt.dart';
import 'widgets/custom_headers_editor.dart';
import 'widgets/from_row.dart';
import 'widgets/html_body_card.dart';
import 'widgets/recipient_field.dart';
import 'widgets/rich_body_editor.dart';
import 'widgets/send_result_sheet.dart';

/// The composer — the app's home screen.
///
/// Compose state lives here rather than in a provider: it belongs to this
/// screen, and keeping it local makes the autosave lifecycle (debounce, app
/// backgrounding, navigating away) easy to reason about.
class ComposeScreen extends ConsumerStatefulWidget {
  const ComposeScreen({super.key, this.draftId});

  /// Set when reopening an existing draft or outbox entry.
  final int? draftId;

  @override
  ConsumerState<ComposeScreen> createState() => _ComposeScreenState();
}

class _ComposeScreenState extends ConsumerState<ComposeScreen>
    with WidgetsBindingObserver {
  AppLocalizations get _l => AppLocalizations.of(context);

  final _localPart = TextEditingController();
  final _displayName = TextEditingController();
  final _subject = TextEditingController();
  final _plainBody = TextEditingController();
  final _replyTo = TextEditingController();

  late final QuillController _quill = QuillController.basic();
  final FocusNode _quillFocus = FocusNode();

  OutgoingMessage? _message;
  List<MessageAttachment> _attachments = const [];

  bool _loading = true;
  bool _sending = false;
  bool _showCcBcc = false;
  bool _showAdvanced = false;

  /// Debounces autosave so every keystroke is not a database write.
  Timer? _autosaveTimer;

  /// Set once the message is sent or explicitly discarded, so the autosave on
  /// dispose does not resurrect it as a draft.
  bool _finished = false;

  /// Held from the start, so the save on dispose still works once `ref` can
  /// no longer be read.
  late final MessageRepository _messages;
  late final ShareIntake _shares;

  /// The row id once the message has been written. Kept apart from
  /// [_message] so queued saves agree on it even after this screen is gone.
  int? _savedId;

  /// Saves run one after another, never side by side, so two saves of a new
  /// message cannot create two drafts.
  Future<void> _saveQueue = Future.value();

  /// The body a new message starts with (the signature, if any). A message
  /// whose body is still exactly this, with nothing else filled in, is not
  /// worth keeping as a draft.
  String _seedPlain = '';

  /// The imported HTML email, when the body is one; read again from the
  /// message when a draft is reopened.
  ImportedHtml? _imported;

  /// The imported file's name, known only right after importing it.
  String? _importedName;

  @override
  void initState() {
    super.initState();
    _messages = ref.read(messageRepositoryProvider);
    _shares = ref.read(shareIntakeProvider);
    WidgetsBinding.instance.addObserver(this);
    _quill.addListener(_scheduleAutosave);
    _load();
  }

  /// Takes a waiting share, once this composer is ready for it.
  ///
  /// Only the composer for a brand-new message takes shares, so sharing into
  /// the app cannot silently alter a draft being edited; the app opens a
  /// fresh composer for it instead.
  void _takeShare() {
    if (!mounted || _loading || widget.draftId != null) return;
    final content = _shares.take();
    if (content != null) unawaited(_acceptShared(content));
  }

  Future<void> _acceptShared(SharedContent content) async {
    if (!mounted || content.isEmpty) return;

    final text = content.text;
    if (text != null && text.trim().isNotEmpty) {
      // Shared text becomes the body, appended so nothing already typed is
      // overwritten.
      if (_message?.isHtml ?? true) {
        _quill.document.insert(_quill.document.length - 1, text);
      } else {
        _plainBody.text = _plainBody.text.isEmpty
            ? text
            : [_plainBody.text, text].join('\n');
      }
    }

    // An HTML file shared or opened with the app is the email itself, not
    // an attachment. Only the first one: a mail has one body.
    final htmlFile = content.files.where(content.isHtml).firstOrNull;
    if (htmlFile != null) await _useHtmlFile(htmlFile);
    final others = content.files.where((f) => f != htmlFile).toList();

    if (others.isNotEmpty) {
      final messageId = await _ensureSaved();
      if (messageId != null) {
        final repository = ref.read(attachmentRepositoryProvider);
        for (final file in others) {
          await repository.add(messageId: messageId, source: file);
        }
        await _reloadAttachments(messageId);
      }
    }

    await _shares.markHandled();
    if (mounted) {
      if (others.isNotEmpty) {
        _snack(_l.sharedFilesAdded(others.length));
      } else if (htmlFile == null) {
        _snack(_l.sharedTextAdded);
      }
    }
    _scheduleAutosave();
  }

  Future<void> _load() async {
    OutgoingMessage? message;
    if (widget.draftId != null) {
      message = await _messages.getById(widget.draftId!);
      if (message != null && message.status != MessageStatus.draft) {
        message = await _reopenAsDraft(message);
      }
    }
    final settings = await ref.read(settingsRepositoryProvider).get();
    message ??= _seedNewMessage(
      await ref.read(domainRepositoryProvider).getDefault(),
      settings,
    );

    if (!mounted) return;
    final loaded = message;
    setState(() {
      _message = loaded;
      _localPart.text = loaded.localPart;
      _displayName.text = loaded.displayName;
      _subject.text = loaded.subject;
      _plainBody.text = loaded.bodyPlain;
      _replyTo.text = loaded.replyTo ?? '';
      _showCcBcc = loaded.cc.isNotEmpty || loaded.bcc.isNotEmpty;
      _showAdvanced =
          loaded.customHeaders.isNotEmpty || (loaded.replyTo?.isNotEmpty ?? false);
      _loading = false;
    });

    _savedId = loaded.id;
    if (loaded.isRawHtml) {
      try {
        _imported = ImportedHtml.parse(loaded.bodyHtml!);
      } on FormatException {
        _imported = null;
      }
    }
    _restoreRichDocument(loaded);
    if (loaded.id == null) _seedPlain = _withBody(loaded).bodyPlain.trim();
    if (loaded.id != null) await _reloadAttachments(loaded.id!);

    if (widget.draftId == null) {
      _shares.pending.addListener(_takeShare);
      _takeShare();
    }
  }

  /// Editing a message from the outbox takes it out of the queue first, so
  /// the edits are saved and the old version is not sent meanwhile.
  ///
  /// When it is being sent right now, it stays as it is and opens read-only
  /// in effect: nothing is saved over it.
  Future<OutgoingMessage> _reopenAsDraft(OutgoingMessage message) async {
    if (message.status != MessageStatus.queued &&
        message.status != MessageStatus.failed) {
      return message;
    }
    final reopened = await _messages.reopenAsDraft(message);
    if (reopened != null) {
      if (mounted) _snack(_l.movedBackToDrafts);
      return reopened;
    }
    if (mounted) _snack(_l.beingSentNoChanges);
    return (await _messages.getById(message.id!)) ?? message;
  }

  /// A blank message carrying the configured defaults.
  ///
  /// The signature is placed in the body rather than appended at send time, so
  /// it is visible and editable like any other text.
  OutgoingMessage _seedNewMessage(MailDomain? domain, AppSettings settings) {
    final blank = OutgoingMessage.blank(
      domain: domain,
      isHtml: settings.composeHtmlByDefault,
    );
    final signature = settings.defaultSignature;
    if (signature == null || signature.trim().isEmpty) return blank;

    // Two blank lines above it, the usual convention.
    final spaced = ['', '', signature].join('\n');
    if (!blank.isHtml) return blank.copyWith(bodyPlain: spaced);
    _quill.document.insert(0, spaced);
    return blank;
  }

  /// Rebuilds the editor document from the saved Delta, so reopening a draft
  /// gets its formatting back rather than a flattened copy.
  void _restoreRichDocument(OutgoingMessage message) {
    final json = message.bodyDeltaJson;
    if (json == null || json.isEmpty) return;
    try {
      final decoded = jsonDecode(json);
      if (decoded is! List) return;
      _quill.document = Document.fromJson(decoded);
    } catch (_) {
      // A corrupt document must not block editing; the plain text is still
      // there and the user can carry on.
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _autosaveTimer?.cancel();
    _shares.pending.removeListener(_takeShare);
    _quill.removeListener(_scheduleAutosave);
    // Navigating away must not lose work.
    unawaited(_persistDraft());
    _quill.dispose();
    _quillFocus.dispose();
    for (final c in [
      _localPart,
      _displayName,
      _subject,
      _plainBody,
      _replyTo,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Backgrounding the app is the other way work gets lost.
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      unawaited(_persistDraft());
    }
  }

  // --------------------------------------------------------------- mutation

  void _update(OutgoingMessage Function(OutgoingMessage) change) {
    final current = _message;
    if (current == null) return;
    setState(() => _message = change(current));
    _scheduleAutosave();
  }

  void _scheduleAutosave() {
    _autosaveTimer?.cancel();
    _autosaveTimer = Timer(
      const Duration(milliseconds: 900),
      () => unawaited(_persistDraft()),
    );
  }

  /// Folds the editor's current content into the message.
  ///
  /// In rich mode both bodies are produced: HTML for clients that render it,
  /// and a plain-text alternative derived from the same document. In plain
  /// mode only the plain body exists, and `bodyHtml` is cleared so no
  /// `text/html` part can be built from a stale value.
  OutgoingMessage _withBody(OutgoingMessage message) {
    // An imported email is sent as it is; the editor plays no part.
    final imported = _imported;
    if (imported != null) {
      return message.copyWith(
        isHtml: true,
        bodyHtml: imported.html,
        bodyPlain: imported.plainText,
        bodyDeltaJson: null,
      );
    }
    if (!message.isHtml) {
      return message.copyWith(bodyPlain: _plainBody.text, bodyHtml: null);
    }
    final ops = _quill.document.toDelta().toJson().cast<Map<String, dynamic>>();
    return message.copyWith(
      bodyDeltaJson: jsonEncode(ops),
      bodyHtml: BodyConverter.isEmpty(ops) ? null : BodyConverter.toHtml(ops),
      bodyPlain: BodyConverter.toPlainText(ops),
    );
  }

  /// Writes the in-progress message to the drafts table.
  ///
  /// The content is captured now, synchronously, and written in turn after
  /// any save already running.
  Future<void> _persistDraft() {
    final message = _message;
    if (message == null || _finished) return Future.value();
    if (message.status != MessageStatus.draft) return Future.value();

    final withBody = _withBody(message);
    if (!withBody.hasContent || _isUntouchedNewMessage(withBody)) {
      return Future.value();
    }
    return _write(withBody);
  }

  /// True for a new message holding nothing but its starting signature.
  bool _isUntouchedNewMessage(OutgoingMessage message) =>
      _savedId == null &&
      _attachments.isEmpty &&
      message.subject.trim().isEmpty &&
      message.allRecipients.isEmpty &&
      message.bodyPlain.trim() == _seedPlain;

  /// Queues one write and returns the row id.
  Future<int> _write(OutgoingMessage snapshot) {
    final result = _saveQueue.then((_) async {
      if (_finished) return _savedId ?? -1;
      final id = await _messages.save(
        snapshot.copyWith(id: _savedId, updatedAt: DateTime.now()),
      );
      if (_savedId == null) {
        _savedId = id;
        // Only the id is taken from the save: anything typed meanwhile stays.
        if (mounted) setState(() => _message = _message?.copyWith(id: id));
      }
      return id;
    });
    _saveQueue = result.then((_) {}, onError: (_) {});
    return result;
  }

  /// Returns the message's row id, saving it first if it does not have one.
  ///
  /// Attachments are stored against a message id, so a brand-new message has
  /// to become a real draft before anything can be attached to it.
  Future<int?> _ensureSaved() async {
    final message = _message;
    if (message == null) return null;
    if (_savedId != null) return _savedId;
    // Wait for a save already under way, which may have created the row.
    await _saveQueue;
    if (_savedId != null) return _savedId;
    return _write(_withBody(message));
  }

  Future<void> _reloadAttachments(int messageId) async {
    final loaded = await ref
        .read(attachmentRepositoryProvider)
        .forMessage(messageId);
    if (mounted) setState(() => _attachments = loaded);
  }

  void _applyPreset(IdentityPreset preset) {
    _localPart.text = preset.localPart;
    _displayName.text = preset.displayName;
    if (preset.replyTo != null) _replyTo.text = preset.replyTo!;
    _update(
      (m) => m.copyWith(
        localPart: preset.localPart,
        displayName: preset.displayName,
        replyTo: preset.replyTo ?? m.replyTo,
      ),
    );
  }

  void _selectDomain(MailDomain domain) {
    // Switching domain keeps whatever identity was typed; it only fills blanks.
    _update((m) {
      var next = m.withDomain(domain);
      if (next.localPart.isEmpty &&
          (domain.defaultLocalPart?.isNotEmpty ?? false)) {
        _localPart.text = domain.defaultLocalPart!;
        next = next.copyWith(localPart: domain.defaultLocalPart);
      }
      if (next.displayName.isEmpty &&
          (domain.defaultDisplayName?.isNotEmpty ?? false)) {
        _displayName.text = domain.defaultDisplayName!;
        next = next.copyWith(displayName: domain.defaultDisplayName);
      }
      return next;
    });
  }

  // ----------------------------------------------------------- body mode

  /// Switches between rich and plain, warning before anything is lost.
  Future<void> _toggleMode(bool rich) async {
    final message = _message;
    if (message == null || message.isHtml == rich) return;

    if (!rich) {
      final ops = _quill.document
          .toDelta()
          .toJson()
          .cast<Map<String, dynamic>>();
      final hasFormatting = ops.any(
        (op) => op['attributes'] != null || op['insert'] is! String,
      );
      if (hasFormatting) {
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(_l.toPlainTitle),
            content: Text(_l.toPlainBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(_l.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(_l.switchLabel),
              ),
            ],
          ),
        );
        if (!(confirmed ?? false)) return;
      }
      // Carry the text across so switching does not start from nothing.
      _plainBody.text = BodyConverter.toPlainText(ops);
    } else {
      // Back to rich: if the text was edited in plain mode, keep the edited
      // text. The earlier formatting cannot be matched up with it, so it goes,
      // after a warning when there was any.
      final ops = _quill.document
          .toDelta()
          .toJson()
          .cast<Map<String, dynamic>>();
      final edited =
          _plainBody.text.trim() != BodyConverter.toPlainText(ops).trim();
      if (edited) {
        final hadFormatting = ops.any(
          (op) => op['attributes'] != null || op['insert'] is! String,
        );
        if (hadFormatting) {
          final confirmed = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: Text(_l.toRichTitle),
              content: Text(_l.toRichBody),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text(_l.cancel),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: Text(_l.switchLabel),
                ),
              ],
            ),
          );
          if (!(confirmed ?? false)) return;
        }
        _quill.document = Document()..insert(0, _plainBody.text);
      }
    }

    _update((m) => m.copyWith(isHtml: rich));
  }

  // ------------------------------------------------------------ html email

  /// Lets the user pick an HTML file to send as the email.
  Future<void> _pickHtmlFile() async {
    final picked = await FilePicker.pickFile(
      dialogTitle: _l.useHtmlFile,
      type: FileType.custom,
      allowedExtensions: const ['html', 'htm'],
    );
    final path = picked?.path;
    if (path == null) return;
    await _useHtmlFile(File(path), name: picked!.name);
  }

  /// Makes [file] the body of this email.
  ///
  /// The subject is filled from the page title when it is still empty. Any
  /// text typed in the editor is replaced, after asking.
  Future<void> _useHtmlFile(File file, {String? name}) async {
    final ImportedHtml imported;
    try {
      imported = ImportedHtml.parse(await file.readAsString());
    } on HtmlImportException catch (error) {
      if (mounted) {
        _snack(switch (error.problem) {
          HtmlImportProblem.tooLarge => _l.htmlTooLarge,
          HtmlImportProblem.notHtml => _l.htmlNotHtml,
        });
      }
      return;
    } on FileSystemException {
      if (mounted) _snack(_l.fileUnreadable);
      return;
    }
    if (!mounted) return;

    final typed = _imported == null && _hasTypedText();
    if (typed) {
      final confirmed = await _confirm(
        title: _l.replaceTextTitle,
        message: _l.replaceTextBody,
        action: _l.replace,
      );
      if (!confirmed || !mounted) return;
    }

    _imported = imported;
    _importedName = name ?? file.uri.pathSegments.lastOrNull;
    if (_subject.text.trim().isEmpty && imported.title.isNotEmpty) {
      _subject.text = imported.title;
    }
    _update(
      (m) => m.copyWith(
        isHtml: true,
        subject: _subject.text,
        bodyHtml: imported.html,
        bodyPlain: imported.plainText,
        bodyDeltaJson: null,
      ),
    );
  }

  /// Goes back to writing the message by hand, with an empty editor.
  Future<void> _removeHtml() async {
    final confirmed = await _confirm(
      title: _l.removeHtmlTitle,
      message: _l.removeHtmlBody,
      action: _l.remove,
    );
    if (!confirmed || !mounted) return;
    _imported = null;
    _importedName = null;
    _quill.document = Document();
    _plainBody.clear();
    _update(
      (m) => m.copyWith(
        isHtml: true,
        bodyHtml: null,
        bodyPlain: '',
        bodyDeltaJson: null,
      ),
    );
  }

  void _previewHtml() {
    final imported = _imported;
    if (imported == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => HtmlPreviewScreen(imported: imported),
      ),
    );
  }

  /// Whether the editor holds anything beyond the starting signature.
  bool _hasTypedText() {
    final message = _message;
    if (message == null) return false;
    final text = _withBody(message).bodyPlain.trim();
    return text.isNotEmpty && text != _seedPlain;
  }

  Future<bool> _confirm({
    required String title,
    required String message,
    required String action,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(_l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(action),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  // ----------------------------------------------------------- attachments

  Future<void> _pickFiles() async {
    final messageId = await _ensureSaved();
    if (messageId == null) return;

    final picked = await FilePicker.pickFiles(
      dialogTitle: _l.attachFiles,
    );
    if (picked.isEmpty) return;

    final repository = ref.read(attachmentRepositoryProvider);
    for (final file in picked) {
      final path = file.path;
      if (path == null) continue;
      await repository.add(
        messageId: messageId,
        source: File(path),
        fileName: file.name,
      );
    }
    await _reloadAttachments(messageId);
    _scheduleAutosave();
  }

  /// Attaches an image and drops a `cid:` reference into the body, so it shows
  /// where it was inserted rather than as a trailing attachment.
  Future<void> _insertInlineImage() async {
    final messageId = await _ensureSaved();
    if (messageId == null) return;

    final picked = await FilePicker.pickFile(
      dialogTitle: _l.insertImage,
      type: FileType.image,
    );
    final path = picked?.path;
    if (path == null) return;

    final attachment = await ref
        .read(attachmentRepositoryProvider)
        .add(
          messageId: messageId,
          source: File(path),
          fileName: picked!.name,
          inline: true,
        );

    final index = _quill.selection.baseOffset.clamp(
      0,
      _quill.document.length - 1,
    );
    _quill.document.insert(
      index,
      BlockEmbed.image('cid:${attachment.contentId}'),
    );

    await _reloadAttachments(messageId);
    _scheduleAutosave();
  }

  Future<void> _removeAttachment(MessageAttachment attachment) async {
    await ref.read(attachmentRepositoryProvider).remove(attachment);
    final messageId = _message?.id;
    if (messageId != null) await _reloadAttachments(messageId);
  }

  // ------------------------------------------------------------------ actions

  Future<void> _send() async {
    final message = _message;
    if (message == null || _sending) return;

    if (message.domainId == null) {
      _snack(_l.chooseDomainFirst);
      return;
    }
    if (!message.hasRecipients) {
      _snack(_l.addRecipientFirst);
      return;
    }

    setState(() => _sending = true);
    // Let a pending autosave land first, so the send claims that same row
    // instead of inserting a second copy of the message.
    await _saveQueue;
    if (!mounted) return;

    final host = ref
        .read(domainsProvider)
        .value
        ?.where((d) => d.id == message.domainId)
        .firstOrNull
        ?.host;
    final coordinator = ref.read(sendCoordinatorProvider);

    final choice = await showSendSheet(
      context: context,
      host: host,
      // A retry from the sheet sends the stored copy, which already knows its
      // row and its attempts.
      attempt: (onProgress) => coordinator.send(
        _withBody(_message!).copyWith(id: _savedId),
        onProgress: onProgress,
      ),
      onSettled: (result) {
        _savedId = result.message.id ?? _savedId;
        _message = result.message;
        // Sent or waiting in "To send": either way this screen is done with it.
        _finished =
            result.outcome.success || result.outcome.isRetryable;
      },
    );

    if (!mounted) return;
    setState(() => _sending = false);
    switch (choice) {
      case SendSheetChoice.writeNew:
        context.go(Routes.freshCompose());
      case SendSheetChoice.seeSent:
        context.go(Routes.sent);
      case SendSheetChoice.seeOutbox:
        context.go(Routes.outbox);
      case SendSheetChoice.edit:
        break;
    }
  }

  Future<void> _saveDraft() async {
    await _persistDraft();
    if (!mounted) return;
    _finished = true;
    _snack(_l.savedToDrafts);
    context.go(Routes.drafts);
  }

  Future<void> _discard() async {
    final message = _message;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_l.discardTitle),
        content: Text(_l.discardBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(_l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(_l.discard),
          ),
        ],
      ),
    );
    if (!(confirmed ?? false)) return;

    _finished = true;
    // A save may be under way; let it land so the delete removes it too.
    await _saveQueue;
    final id = _savedId ?? message?.id;
    if (id != null) await _messages.delete(id);
    // A brand-new screen, not this one reused with its old text.
    if (mounted) context.go(Routes.freshCompose());
  }

  /// Opens the sender editor: domain, saved identities, address and name.
  Future<void> _editSender(List<MailDomain> domains) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => StatefulBuilder(
      builder: (sheetContext, setSheet) {
        final message = _message!;
        final selected = domains
            .where((d) => d.id == message.domainId)
            .firstOrNull;
        void refresh(VoidCallback change) {
          change();
          setSheet(() {});
        }

        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            0,
            20,
            20 + MediaQuery.viewInsetsOf(sheetContext).bottom,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _l.senderTitle,
                  style: Theme.of(sheetContext).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                FromRow(
                  domains: domains,
                  selectedDomain: selected,
                  localPart: message.localPart,
                  displayName: message.displayName,
                  localPartController: _localPart,
                  displayNameController: _displayName,
                  onDomainChanged: (d) => refresh(() => _selectDomain(d)),
                  onLocalPartChanged: (v) => refresh(
                    () => _update((m) => m.copyWith(localPart: v)),
                  ),
                  onDisplayNameChanged: (v) => refresh(
                    () => _update((m) => m.copyWith(displayName: v)),
                  ),
                  onPresetSelected: (p) => refresh(() => _applyPreset(p)),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => Navigator.of(sheetContext).pop(),
                  child: Text(_l.ok),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );

  PhoneContacts get _contacts => ref.read(phoneContactsProvider);

  /// Matching contacts, only once the user turned the suggestions on.
  Future<List<AddressSuggestion>> _searchContacts(String query) async {
    final choice = ref.read(settingsProvider).value?.contactSuggestions;
    if (choice != ContactSuggestions.on) return const [];
    return _contacts.search(query);
  }

  Future<void> _contactsLater() async {
    await ref
        .read(settingsRepositoryProvider)
        .update((s) => s.copyWith(contactSuggestions: ContactSuggestions.off));
    _snack(_l.contactsLater);
  }

  Future<void> _allowContacts() async {
    final allowed = await turnOnContactSuggestions(
      _contacts,
      ref.read(settingsRepositoryProvider),
    );
    if (!allowed && mounted) _snack(_l.contactsDenied);
  }

  /// Addresses already sent to that match [query], minus those in [current].
  List<AddressSuggestion> _suggest(String query, List<String> current) {
    final used = ref.read(usedAddressesProvider).value ?? const [];
    return matchSuggestions(
      query,
      used.map(
        (u) => AddressSuggestion(
          address: u.address,
          source: SuggestionSource.history,
          lastSent: u.lastSent,
        ),
      ),
      exclude: current,
    );
  }

  void _snack(String text) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(text)));

  // -------------------------------------------------------------------- view

  @override
  Widget build(BuildContext context) {
    final domainsAsync = ref.watch(domainsProvider);
    // Kept listening, so suggestions are ready by the first letter typed.
    ref.watch(usedAddressesProvider);
    final contactChoice = ref.watch(settingsProvider).value?.contactSuggestions;
    final message = _message;

    if (_loading || message == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final domains = domainsAsync.value ?? const <MailDomain>[];
    final l = AppLocalizations.of(context);
    final labelWidth = kitLabelColumnWidth(context, [
      l.from,
      l.to,
      l.cc,
      l.bcc,
      l.subject,
    ]);
    final selected = domains
        .where((d) => d.id == message.domainId)
        .firstOrNull;

    return Scaffold(
      appBar: KitHomeHeader(
        onSettings: () => context.push(Routes.settings),
        actions: [
          IconButton(
            tooltip: l.saveDraft,
            icon: const Icon(Icons.drafts_outlined),
            onPressed: _saveDraft,
          ),
          IconButton(
            tooltip: l.discard,
            icon: const Icon(Icons.delete_outline),
            onPressed: _discard,
          ),
        ],
      ),
      body: domains.isEmpty
          ? const _NoDomains()
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              children: [
                KitCard(
                  children: [
                    FromSummary(
                      domain: selected,
                      localPart: message.localPart,
                      displayName: message.displayName,
                      onTap: () => _editSender(domains),
                      labelWidth: labelWidth,
                    ),
                    const KitDivider(),
                    RecipientField(
                      inline: true,
                      labelWidth: labelWidth,
                      label: l.to,
                      addresses: message.to,
                      onChanged: (v) => _update((m) => m.copyWith(to: v)),
                      suggest: (q) => _suggest(q, message.to),
                      pickContact: _contacts.pick,
                      searchMore: _searchContacts,
                      prompt: contactChoice == ContactSuggestions.ask
                          ? ContactsPrompt(
                              onLater: _contactsLater,
                              onAllow: _allowContacts,
                            )
                          : null,
                      trailing: TextButton(
                        onPressed: () => setState(() => _showCcBcc = !_showCcBcc),
                        child: Text(_showCcBcc ? l.hideCcBcc : l.showCcBcc),
                      ),
                    ),
                    if (_showCcBcc) ...[
                      const KitDivider(),
                      RecipientField(
                        inline: true,
                        labelWidth: labelWidth,
                        label: l.cc,
                        addresses: message.cc,
                        onChanged: (v) => _update((m) => m.copyWith(cc: v)),
                        suggest: (q) => _suggest(q, message.cc),
                        pickContact: _contacts.pick,
                        searchMore: _searchContacts,
                      ),
                      const KitDivider(),
                      RecipientField(
                        inline: true,
                        labelWidth: labelWidth,
                        label: l.bcc,
                        addresses: message.bcc,
                        onChanged: (v) => _update((m) => m.copyWith(bcc: v)),
                        suggest: (q) => _suggest(q, message.bcc),
                        pickContact: _contacts.pick,
                        searchMore: _searchContacts,
                      ),
                    ],
                    const KitDivider(),
                    Padding(
                      padding: const EdgeInsets.only(left: 16, right: 16),
                      child: Row(
                        children: [
                          SizedBox(
                            width: labelWidth,
                            child: Text(
                              l.subject,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: KitColors.of(context).textMuted,
                                  ),
                            ),
                          ),
                          Expanded(
                            child: TextField(
                              controller: _subject,
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                filled: false,
                                contentPadding: EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                              ),
                              textCapitalization: TextCapitalization.sentences,
                              onChanged: (v) =>
                                  _update((m) => m.copyWith(subject: v)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                if (_imported case final imported?)
                  HtmlBodyCard(
                    imported: imported,
                    fileName: _importedName,
                    onPreview: _previewHtml,
                    onReplace: _pickHtmlFile,
                    onRemove: _removeHtml,
                  )
                else ...[
                  KitCard(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                    children: [
                      RichBodyEditor(
                        isHtml: message.isHtml,
                        quillController: _quill,
                        plainController: _plainBody,
                        quillFocusNode: _quillFocus,
                        onToggleMode: _toggleMode,
                        // Inline images are stored as cid: references; the
                        // editor needs the attachments to resolve them.
                        attachments: _attachments,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton.icon(
                      onPressed: _pickHtmlFile,
                      icon: const Icon(Icons.html_outlined),
                      label: Text(l.useHtmlFile),
                    ),
                  ),
                ],

                const SizedBox(height: 16),
                KitCard(
                  padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
                  children: [
                    AttachmentList(
                      attachments: _attachments,
                      warnAboveBytes: ref
                              .watch(settingsProvider)
                              .value
                              ?.attachmentWarnBytes ??
                          AppSettings.defaultAttachmentWarnBytes,
                      // An imported email cannot point at inline images.
                      allowInlineImages: message.isHtml && _imported == null,
                      onAddFiles: _pickFiles,
                      onAddInlineImage: _insertInlineImage,
                      onRemove: _removeAttachment,
                    ),
                  ],
                ),

                const SizedBox(height: 8),
                _Advanced(
                  expanded: _showAdvanced,
                  onToggle: () =>
                      setState(() => _showAdvanced = !_showAdvanced),
                  children: [
                    TextField(
                      controller: _replyTo,
                      decoration: InputDecoration(
                        labelText: l.replyTo,
                        helperText: l.replyToHelp,
                      ),
                      keyboardType: TextInputType.emailAddress,
                      autocorrect: false,
                      onChanged: (v) => _update(
                        (m) => m.copyWith(replyTo: v.trim().isEmpty ? null : v),
                      ),
                    ),
                    const SizedBox(height: 16),
                    CustomHeadersEditor(
                      headers: message.customHeaders,
                      onChanged: (headers) =>
                          _update((m) => m.copyWith(customHeaders: headers)),
                    ),
                  ],
                ),
              ],
            ),
      floatingActionButton: domains.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: _sending ? null : _send,
              icon: _sending
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send),
              label: Text(_sending ? l.sending : l.send),
            ),
    );
  }
}

class _Advanced extends StatelessWidget {
  const _Advanced({
    required this.expanded,
    required this.onToggle,
    required this.children,
  });

  final bool expanded;
  final VoidCallback onToggle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      TextButton.icon(
        onPressed: onToggle,
        icon: Icon(expanded ? Icons.expand_less : Icons.expand_more),
        label: Text(AppLocalizations.of(context).replyToAndHeaders),
      ),
      if (expanded) ...children,
    ],
  );
}

class _NoDomains extends StatelessWidget {
  const _NoDomains();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.dns_outlined, size: 56),
          const SizedBox(height: 16),
          Text(
            l.noDomainsTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(l.noDomainsCompose, textAlign: TextAlign.center),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => context.push(Routes.domains),
            icon: const Icon(Icons.add),
            label: Text(l.domainAdd),
          ),
        ],
      ),
    ),
  );
  }
}
