// MailGyver - a fork of Manymail.
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import 'dart:convert';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mailgyver/data/db/database.dart';
import 'package:mailgyver/data/repositories/domain_repository.dart';
import 'package:mailgyver/data/repositories/settings_repository.dart';
import 'package:mailgyver/data/secure/credential_store.dart';
import 'package:mailgyver/features/settings/export_import/config_crypto.dart';
import 'package:mailgyver/features/settings/export_import/config_export.dart';

/// A domain repository that breaks partway through an import.
class _BreaksOnPreset extends DomainRepository {
  _BreaksOnPreset(super.db, super.credentials);

  @override
  Future<int> createPreset(
    int domainId, {
    required String name,
    required String localPart,
    required String displayName,
    String? replyTo,
    String? signature,
  }) => throw StateError('disk full');
}

/// "Replace everything" must never leave the configuration half gone.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late MailGyverDatabase db;
  late CredentialStore credentials;
  late DomainRepository domains;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    db = MailGyverDatabase.forTesting(NativeDatabase.memory());
    credentials = CredentialStore();
    domains = DomainRepository(db, credentials);
    await domains.create(
      const DomainInput(
        label: 'Existant',
        domain: 'old.example',
        host: 'smtp.old.example',
        port: 587,
        security: SmtpSecurity.starttls,
        authMode: SmtpAuthMode.auto,
        username: 'alex',
      ),
      password: 'ancien',
    );
  });
  tearDown(() => db.close());

  String file(List<Map<String, dynamic>> domainList) => jsonEncode({
    'format': ConfigCrypto.formatMarker,
    'version': ConfigCrypto.formatVersion,
    'encrypted': false,
    'payload': {'domains': domainList},
  });

  Map<String, dynamic> domain(String name, {Object port = 465}) => {
    'label': name,
    'domain': '$name.example',
    'host': 'smtp.$name.example',
    'port': port,
    'security': 'implicitTls',
    'presets': [
      {'name': 'Lettre', 'localPart': 'lettre'},
    ],
  };

  ConfigImport importer(DomainRepository repository) => ConfigImport(
    domains: repository,
    settings: SettingsRepository(db),
  );

  test('a bad value is refused before anything changes', () async {
    for (final bad in [domain('nouveau', port: 'abc'), domain('x', port: 0)]) {
      await expectLater(
        importer(domains).preview(fileContents: file([bad])),
        throwsA(isA<ConfigCryptoException>()),
      );
    }
    expect((await domains.getAll()).single.label, 'Existant');
  });

  test('a failure halfway through leaves everything as it was', () async {
    final failing = _BreaksOnPreset(db, credentials);
    final preview = await importer(
      failing,
    ).preview(fileContents: file([domain('nouveau')]));

    await expectLater(
      importer(failing).apply(preview, ImportMode.replace),
      throwsStateError,
    );

    final left = await domains.getAll();
    expect(left.single.label, 'Existant');
    expect(await domains.passwordFor(left.single), 'ancien');
  });

  test('a successful replace swaps the domains and their passwords', () async {
    final old = (await domains.getAll()).single;
    final preview = await importer(
      domains,
    ).preview(fileContents: file([domain('nouveau')]));

    expect(await importer(domains).apply(preview, ImportMode.replace), 1);

    final now = await domains.getAll();
    expect(now.single.label, 'nouveau');
    expect(await credentials.read(old.credentialKeyId), isNull);
    expect(await domains.getPresets(now.single.id), hasLength(1));
  });

  test('a file asking for absurd decryption costs is refused', () async {
    await expectLater(
      ConfigCrypto.decrypt(
        envelope: {
          'format': ConfigCrypto.formatMarker,
          'encrypted': true,
          'kdf': {'salt': 'AAAA', 'memoryKiB': 1 << 30, 'iterations': 2},
          'cipher': <String, dynamic>{},
        },
        passphrase: 'x',
      ),
      throwsA(isA<ConfigCryptoException>()),
    );
  });
}
