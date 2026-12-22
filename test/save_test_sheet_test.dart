// MailGyver - a fork of Manymail.
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mailgyver/data/models/enums.dart';
import 'package:mailgyver/features/domains/save_test_sheet.dart';
import 'package:mailgyver/kit/kit_colors.dart';
import 'package:mailgyver/kit/kit_theme.dart';
import 'package:mailgyver/l10n/app_localizations.dart';
import 'package:mailgyver/l10n/app_localizations_fr.dart';
import 'package:mailgyver/l10n/failure_text.dart';
import 'package:mailgyver/providers.dart';
import 'package:mailgyver/smtp/connection_tester.dart';
import 'package:mailgyver/smtp/smtp_config.dart';
import 'package:mailgyver/smtp/smtp_failure.dart';
import 'package:mailgyver/smtp/smtp_session.dart';

/// Reports the steps it is told to, then the report it is given.
class _FakeTester extends ConnectionTester {
  _FakeTester();

  late SmtpStepCallback _onStep;
  final _report = Completer<ConnectionTestReport>();

  void step(SmtpStage stage) =>
      _onStep(SmtpStepResult(stage: stage, ok: true, elapsed: Duration.zero));

  void finish(ConnectionTestReport report) => _report.complete(report);

  @override
  Future<ConnectionTestReport> test(
    SmtpConfig config, {
    String? password,
    SmtpStepCallback? onStep,
  }) {
    _onStep = onStep!;
    return _report.future;
  }
}

ConnectionTestReport _report({SmtpFailure? failure}) => ConnectionTestReport(
  success: failure == null,
  steps: const [],
  transcript: 'S: 220 smtp.exemple.fr',
  capabilities: const [],
  authMechanisms: const {},
  failure: failure,
);

SmtpConfig _config({
  SmtpSecurity security = SmtpSecurity.starttls,
  SmtpAuthMode auth = SmtpAuthMode.auto,
}) => SmtpConfig(
  host: 'smtp.exemple.fr',
  port: 587,
  security: security,
  authMode: auth,
  username: 'lettre@exemple.fr',
  clientDomain: 'exemple.fr',
  allowInsecureCertificate: false,
  timeout: const Duration(seconds: 30),
);

void main() {
  final fr = AppLocalizationsFr();

  /// Opens the sheet from a button and keeps how it was closed.
  Future<(List<SaveTestChoice>, List<int>)> open(
    WidgetTester tester,
    _FakeTester fake,
  ) async {
    final choices = <SaveTestChoice>[];
    final saves = <int>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [connectionTesterProvider.overrideWithValue(fake)],
        child: MaterialApp(
          locale: const Locale('fr'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          theme: kitTheme(brightness: Brightness.light, accent: Accent.teal),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async => choices.add(
                  await showSaveAndTestSheet(
                    context: context,
                    config: _config(),
                    save: () async => saves.add(1),
                  ),
                ),
                child: const Text('ouvrir'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('ouvrir'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    return (choices, saves);
  }

  test('the steps follow the encryption and the authentication', () {
    expect(expectedTestStages(_config()), [
      SmtpStage.connect,
      SmtpStage.greeting,
      SmtpStage.startTls,
      SmtpStage.authenticate,
    ]);
    expect(
      expectedTestStages(
        _config(security: SmtpSecurity.implicitTls, auth: SmtpAuthMode.none),
      ),
      [SmtpStage.connect, SmtpStage.greeting],
    );
  });

  testWidgets('a working connection is saved, then "Done" closes', (
    tester,
  ) async {
    final fake = _FakeTester();
    final (choices, saves) = await open(tester, fake);
    expect(find.text(fr.testingTitle), findsOneWidget);
    expect(find.text('${fr.stepConnectServer}…'), findsOneWidget);

    fake
      ..step(SmtpStage.connect)
      ..step(SmtpStage.greeting);
    await tester.pump();
    expect(find.text('${fr.stepEncrypting}…'), findsOneWidget);
    expect(saves, isEmpty);

    fake.finish(_report());
    await tester.pumpAndSettle();
    expect(saves, hasLength(1));
    expect(find.text(fr.domainSavedTitle), findsOneWidget);

    await tester.tap(find.text(fr.finished));
    await tester.pumpAndSettle();
    expect(choices, [SaveTestChoice.saved]);
  });

  testWidgets('a refused login saves nothing, unless asked', (tester) async {
    final fake = _FakeTester();
    final (choices, saves) = await open(tester, fake);
    final failure = SmtpFailure(
      kind: SmtpFailureKind.permanent,
      stage: SmtpStage.authenticate,
      summary: 'auth failed',
      serverResponse: '535 5.7.8 Authentication failed',
    );
    fake.finish(_report(failure: failure));
    await tester.pumpAndSettle();

    expect(saves, isEmpty);
    expect(find.text(fr.explain(failure).title), findsOneWidget);
    expect(find.text(fr.domainNotSavedYet), findsOneWidget);
    expect(find.text('535 5.7.8 Authentication failed'), findsOneWidget);

    await tester.tap(find.text(fr.saveAnyway));
    await tester.pumpAndSettle();
    expect(saves, hasLength(1));
    expect(choices, [SaveTestChoice.saved]);
  });

  testWidgets('"Fix" closes without saving', (tester) async {
    final fake = _FakeTester();
    final (choices, saves) = await open(tester, fake);
    fake.finish(
      _report(
        failure: SmtpFailure(
          kind: SmtpFailureKind.network,
          stage: SmtpStage.connect,
          summary: 'no route',
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(fr.fixSettings));
    await tester.pumpAndSettle();
    expect(saves, isEmpty);
    expect(choices, [SaveTestChoice.fix]);
  });
}
