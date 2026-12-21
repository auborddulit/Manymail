// MailGyver - a fork of Manymail.
// Copyright (C) 2026 Bunny Pranav
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/db/database.dart';
import 'data/models/app_settings.dart';
import 'data/models/mail_domain.dart';
import 'data/models/outgoing_message.dart';
import 'data/phone_contacts.dart';
import 'data/repositories/attachment_repository.dart';
import 'data/repositories/domain_repository.dart';
import 'data/repositories/message_repository.dart';
import 'data/repositories/send_coordinator.dart';
import 'data/repositories/settings_repository.dart';
import 'data/secure/credential_store.dart';
import 'data/share_intake.dart';
import 'smtp/connection_tester.dart';
import 'smtp/send_service.dart';

/// The single database instance for the UI isolate.
///
/// The outbox worker opens its own connection in its own isolate; WAL mode
/// (set in [MailGyverDatabase.migration]) lets the two coexist.
final databaseProvider = Provider<MailGyverDatabase>((ref) {
  final db = MailGyverDatabase();
  ref.onDispose(db.close);
  return db;
});

final credentialStoreProvider = Provider<CredentialStore>(
  (ref) => CredentialStore(),
);

final domainRepositoryProvider = Provider<DomainRepository>(
  (ref) => DomainRepository(
    ref.watch(databaseProvider),
    ref.watch(credentialStoreProvider),
  ),
);

final messageRepositoryProvider = Provider<MessageRepository>((ref) {
  final repository = MessageRepository(ref.watch(databaseProvider));
  // Settle sends a killed app left "sending", so they do not stay stuck in
  // the outbox. Best-effort: a failure here only leaves them as they were.
  repository.recoverInterruptedSends().ignore();
  // Apply the sent-log retention at each start, not only when the setting is
  // changed, so old sent mail and its files really do go after N days.
  ref
      .read(settingsRepositoryProvider)
      .watch()
      .first
      .then((s) => repository.pruneSentOlderThan(s.sentLogRetentionDays))
      .ignore();
  return repository;
});

final attachmentRepositoryProvider = Provider<AttachmentRepository>((ref) {
  final repository = AttachmentRepository(ref.watch(databaseProvider));
  // Clear files a killed app left behind. Best-effort, like the outbox
  // recovery above.
  repository.sweepOrphanFiles().ignore();
  return repository;
});

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(databaseProvider)),
);

/// Application preferences, live.
final settingsProvider = StreamProvider<AppSettings>(
  (ref) => ref.watch(settingsRepositoryProvider).watch(),
);

/// Share-sheet intake. Watched by the composer.
final shareIntakeProvider = Provider<ShareIntake>((ref) => ShareIntake());

final connectionTesterProvider = Provider<ConnectionTester>(
  (ref) => const ConnectionTester(),
);

final sendServiceProvider = Provider<SendService>(
  (ref) => const SendService(),
);

/// The one path a message takes to the server, used by both the composer and
/// the outbox so their behaviour cannot drift apart.
final sendCoordinatorProvider = Provider<SendCoordinator>(
  (ref) => SendCoordinator(
    messages: ref.watch(messageRepositoryProvider),
    domains: ref.watch(domainRepositoryProvider),
    sender: ref.watch(sendServiceProvider),
    attachments: ref.watch(attachmentRepositoryProvider),
  ),
);

/// All configured domains, in display order.
final domainsProvider = StreamProvider<List<MailDomain>>(
  (ref) => ref.watch(domainRepositoryProvider).watchAll(),
);

/// Identity presets for one domain.
final presetsProvider = StreamProvider.family<List<IdentityPreset>, int>(
  (ref, domainId) =>
      ref.watch(domainRepositoryProvider).watchPresets(domainId),
);

/// Saved drafts, newest first.
final draftsProvider = StreamProvider<List<OutgoingMessage>>(
  (ref) =>
      ref.watch(messageRepositoryProvider).watchByStatus(MessageStatus.draft),
);

/// Queued, in-flight and failed messages.
final outboxProvider = StreamProvider<List<OutgoingMessage>>(
  (ref) => ref.watch(messageRepositoryProvider).watchOutbox(),
);

/// The sent log, filtered by the given search term ('' for everything).
final sentMessagesProvider =
    StreamProvider.family<List<OutgoingMessage>, String>(
      (ref, query) =>
          ref.watch(messageRepositoryProvider).watchSent(query: query),
    );

/// Addresses already sent to, newest first, for the suggestions under "To".
final usedAddressesProvider = StreamProvider<List<UsedAddress>>(
  (ref) => ref.watch(messageRepositoryProvider).watchUsedAddresses(),
);

/// The phone's contacts. Overridden in tests.
final phoneContactsProvider = Provider<PhoneContacts>(
  (ref) => const PhoneContacts(),
);

/// Asks Android for the contacts, and remembers the answer.
///
/// Returns whether the suggestions are now on.
Future<bool> turnOnContactSuggestions(
  PhoneContacts contacts,
  SettingsRepository settings,
) async {
  final allowed = await contacts.allow();
  await settings.update(
    (s) => s.copyWith(
      contactSuggestions: allowed
          ? ContactSuggestions.on
          : ContactSuggestions.off,
    ),
  );
  return allowed;
}
