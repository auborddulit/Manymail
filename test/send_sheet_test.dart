// MailGyver - a fork of Manymail.
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mailgyver/data/models/outgoing_message.dart';
import 'package:mailgyver/features/compose/widgets/send_result_sheet.dart';
import 'package:mailgyver/kit/kit_colors.dart';
import 'package:mailgyver/kit/kit_theme.dart';
import 'package:mailgyver/l10n/app_localizations.dart';
import 'package:mailgyver/l10n/app_localizations_en.dart';
import 'package:mailgyver/l10n/app_localizations_fr.dart';
import 'package:mailgyver/l10n/failure_text.dart';
import 'package:mailgyver/smtp/send_service.dart';
import 'package:mailgyver/smtp/smtp_failure.dart';

void main() {
  final fr = AppLocalizationsFr();
  final en = AppLocalizationsEn();

  SmtpFailure failure(
    SmtpFailureKind kind,
    SmtpStage stage, {
    SendProblem? problem,
    String? address,
  }) => SmtpFailure(
    kind: kind,
    stage: stage,
    summary: 'technical',
    problem: problem,
    rejectedAddress: address,
  );

  SendOutcome failed(SmtpFailure f) =>
      SendOutcome(success: false, transcript: '', failure: f);

  group('the ending of a send', () {
    test('accepted is sent', () {
      expect(
        SendEnding.of(const SendOutcome(success: true, transcript: '')),
        SendEnding.sent,
      );
    });

    test('no network or a busy server waits in To send', () {
      expect(
        SendEnding.of(
          failed(failure(SmtpFailureKind.network, SmtpStage.connect)),
        ),
        SendEnding.waiting,
      );
      expect(
        SendEnding.of(
          failed(failure(SmtpFailureKind.transient, SmtpStage.data)),
        ),
        SendEnding.waiting,
      );
    });

    test('a refusal asks for a change', () {
      expect(
        SendEnding.of(
          failed(failure(SmtpFailureKind.permanent, SmtpStage.envelopeSender)),
        ),
        SendEnding.refused,
      );
      expect(
        SendEnding.refused.defaultChoice,
        SendSheetChoice.edit,
      );
    });
  });

  group('the explanation of a failure', () {
    test('names a refused sender and quotes the address', () {
      final text = fr.explain(
        failure(
          SmtpFailureKind.permanent,
          SmtpStage.envelopeSender,
          address: 'lettre@exemple.fr',
        ),
      );
      expect(text.title, fr.failSenderTitle);
      expect(text.advice, contains('lettre@exemple.fr'));
    });

    test('tells a refused login from a refused mail', () {
      expect(
        en.explain(failure(SmtpFailureKind.permanent, SmtpStage.authenticate))
            .title,
        en.failLoginTitle,
      );
      expect(
        en.explain(failure(SmtpFailureKind.permanent, SmtpStage.data)).title,
        en.failMessageTitle,
      );
    });

    test('a problem found by the app wins over the stage', () {
      expect(
        fr.explain(
          failure(
            SmtpFailureKind.unknown,
            SmtpStage.data,
            problem: SendProblem.maybeDelivered,
          ),
        ).title,
        fr.failMaybeSentTitle,
      );
    });

    test('never leaves the user without a title', () {
      expect(fr.explain(null).title, isNotEmpty);
      for (final kind in SmtpFailureKind.values) {
        for (final stage in SmtpStage.values) {
          expect(fr.explain(failure(kind, stage)).title, isNotEmpty);
        }
      }
    });
  });

  testWidgets('the sheet shows the steps, then the ending', (tester) async {
    late void Function(SendStep) report;
    final done = Completer<SendResult>();

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        theme: kitTheme(brightness: Brightness.light, accent: Accent.teal),
        home: Scaffold(
          body: SendSheet(
            host: 'smtp.exemple.fr',
            attempt: (onProgress) {
              report = onProgress;
              onProgress(SendStep.connecting);
              return done.future;
            },
            onSettled: (_) {},
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Connexion à smtp.exemple.fr…'), findsOneWidget);

    report(SendStep.sending);
    await tester.pump();
    expect(find.text('Envoi de la lettre…'), findsOneWidget);
    expect(find.text(fr.sheetCanLeave), findsOneWidget);

    done.complete((
      outcome: const SendOutcome(success: true, transcript: ''),
      message: OutgoingMessage(
        status: MessageStatus.sent,
        domainId: 1,
        domainSnapshot: 'exemple.fr',
        localPart: 'lettre',
        displayName: 'Camille',
        to: const ['lettre@listes.exemple.fr'],
        subject: 'La Lettre du Jardin',
        createdAt: DateTime(2026, 12, 2),
        updatedAt: DateTime(2026, 12, 2),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text(fr.sentTitle), findsOneWidget);
    expect(find.text('à lettre@listes.exemple.fr'), findsOneWidget);
    expect(find.text(fr.writeNewMail), findsOneWidget);
  });
}
