// MailGyver - a fork of Manymail.
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mailgyver/app.dart';
import 'package:mailgyver/data/db/database.dart';
import 'package:mailgyver/data/models/outgoing_message.dart';
import 'package:mailgyver/data/repositories/domain_repository.dart';
import 'package:mailgyver/data/repositories/message_repository.dart';
import 'package:mailgyver/data/secure/credential_store.dart';
import 'package:mailgyver/providers.dart';
import 'package:mailgyver/routing/app_router.dart';
import 'package:mailgyver/smtp/smtp_failure.dart';

/// Set to a folder to also keep a picture of each screen.
const _shots = String.fromEnvironment('SHOTS');
const _dark = bool.fromEnvironment('DARK');

Future<void> _font(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    loader.addFont(
      Future.value(ByteData.sublistView(File(f).readAsBytesSync())),
    );
  }
  await loader.load();
}

Future<void> _seed(MailGyverDatabase db) async {
  final domains = DomainRepository(db, CredentialStore());
  final id = await domains.create(
    const DomainInput(
      label: 'Lettre du jardin partagé',
      domain: 'jardin-partage-exemple.fr',
      host: 'smtp.jardin-partage-exemple.fr',
      port: 587,
      security: SmtpSecurity.starttls,
      authMode: SmtpAuthMode.auto,
      username: 'lettre@jardin-partage-exemple.fr',
      defaultLocalPart: 'lettre',
      defaultDisplayName: 'Camille Martin',
      isDefault: true,
    ),
  );
  await domains.createPreset(
    id,
    name: 'Bureau de l\'association',
    localPart: 'bureau',
    displayName: 'Le bureau',
  );
  final messages = MessageRepository(db);
  final now = DateTime(2026, 12, 20, 9, 30);
  OutgoingMessage mail(MessageStatus status, String subject) =>
      OutgoingMessage(
        status: status,
        domainId: id,
        domainSnapshot: 'jardin-partage-exemple.fr',
        hostSnapshot: 'smtp.jardin-partage-exemple.fr',
        domainLabelSnapshot: 'Lettre du jardin partagé',
        localPart: 'lettre',
        displayName: 'Camille Martin',
        to: const ['lettre@listes.jardin-partage-exemple.fr'],
        cc: const ['bureau@jardin-partage-exemple.fr'],
        subject: subject,
        bodyPlain: 'Bonjour à toutes et à tous, voici les nouvelles du mois.',
        createdAt: now,
        updatedAt: now,
        sentAt: status == MessageStatus.sent ? now : null,
      );
  await messages.insert(mail(MessageStatus.draft, 'Préparatifs de la fête'));
  await messages.insert(
    mail(MessageStatus.queued, 'La Lettre du Jardin de décembre').copyWith(
      lastError: 'Network error',
      failureCode: SmtpFailure(
        kind: SmtpFailureKind.network,
        stage: SmtpStage.connect,
        summary: 'Network error',
      ).failureCode,
      retryCount: 2,
      nextRetryAt: now.add(const Duration(minutes: 20)),
    ),
  );
  await messages.insert(
    mail(MessageStatus.sent, 'La Lettre du Jardin de novembre'),
  );
}

void main() {
  testWidgets('no screen overflows with text at 200 %', (tester) async {
    if (_shots.isNotEmpty) {
      const m = '/opt/flutter-sdk/flutter/bin/cache/artifacts/material_fonts/';
      await _font('Roboto', [
        '${m}Roboto-Regular.ttf',
        '${m}Roboto-Medium.ttf',
        '${m}Roboto-Bold.ttf',
      ]);
      await _font('MaterialIcons', ['${m}MaterialIcons-Regular.otf']);
    }
    FlutterSecureStorage.setMockInitialValues({});
    final messenger = tester.binding.defaultBinaryMessenger;
    for (final name in ['mailgyver/share', 'mailgyver/contacts']) {
      messenger.setMockMethodCallHandler(
        MethodChannel(name),
        (call) async => call.method == 'allowed' ? false : null,
      );
    }
    messenger.setMockStreamHandler(
      const EventChannel('mailgyver/share/events'),
      MockStreamHandler.inline(onListen: (_, _) {}),
    );
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    tester.platformDispatcher.platformBrightnessTestValue = _dark
        ? Brightness.dark
        : Brightness.light;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    addTearDown(tester.view.reset);

    final problems = <String>[];
    var screen = 'start';
    final previous = FlutterError.onError;
    FlutterError.onError = (details) =>
        problems.add('$screen: ${details.exceptionAsString().split('\n').first}');

    for (final language in ['en', 'fr']) {
      tester.platformDispatcher.localeTestValue = Locale(language);
      tester.platformDispatcher.localesTestValue = [Locale(language)];
      final db = MailGyverDatabase.forTesting(NativeDatabase.memory());
      await tester.runAsync(() => _seed(db));
      final container = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(db)],
      );

      Future<void> settle() async {
        for (var i = 0; i < 6; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 30)),
          );
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      Future<void> shoot() async {
        if (_shots.isEmpty) return;
        await tester.runAsync(() async {
          final boundary = tester.renderObject<RenderRepaintBoundary>(
            find.byKey(const Key('app')),
          );
          final image = await boundary.toImage();
          final png = await image.toByteData(format: ui.ImageByteFormat.png);
          File('$_shots/$language-$screen.png').writeAsBytesSync(png!.buffer.asUint8List());
        });
      }

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const RepaintBoundary(key: Key('app'), child: MailGyverApp()),
        ),
      );
      await settle();
      final router = container.read(routerProvider);

      for (final (name, route) in [
        ('ecrire', Routes.compose),
        ('brouillons', Routes.drafts),
        ('a-envoyer', Routes.outbox),
        ('envoyes', Routes.sent),
        ('reglages', Routes.settings),
        ('a-propos', Routes.about),
        ('quoi-de-neuf', Routes.whatsNew),
        ('domaines', Routes.domains),
        ('domaine-fiche', Routes.editDomain(1)),
        ('domaine-nouveau', Routes.newDomain),
        ('identites', Routes.presets(1)),
        ('identite-fiche', Routes.editPreset(1, 1)),
      ]) {
        screen = name;
        router.go(route);
        await settle();
        await shoot();
      }

      // The sheets that rise from the bottom.
      screen = 'domaine-panneau';
      router.go(Routes.domains);
      await settle();
      await tester.tap(find.byIcon(Icons.more_vert).first);
      await settle();
      await shoot();

      screen = 'ecrire-expediteur';
      router.go(Routes.compose);
      await settle();
      await tester.tap(find.byIcon(Icons.chevron_right).first);
      await settle();
      await shoot();

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      container.dispose();
    }

    // The composer saves a draft a few seconds after the last change.
    await tester.pump(const Duration(seconds: 10));
    FlutterError.onError = previous;

    expect(problems, isEmpty, reason: problems.join('\n'));
  });
}
