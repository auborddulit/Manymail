// MailGyver - a fork of Manymail.
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mailgyver/data/models/enums.dart';
import 'package:mailgyver/data/models/mail_domain.dart';
import 'package:mailgyver/features/compose/widgets/from_row.dart';
import 'package:mailgyver/kit/kit_colors.dart';
import 'package:mailgyver/kit/kit_theme.dart';
import 'package:mailgyver/kit/kit_widgets.dart';
import 'package:mailgyver/l10n/app_localizations.dart';

void main() {
  final domain = MailDomain(
    id: 1,
    label: 'Exemple',
    domain: 'exemple.fr',
    host: 'smtp.exemple.fr',
    port: 587,
    security: SmtpSecurity.starttls,
    authMode: SmtpAuthMode.auto,
    username: 'camille',
    credentialKeyId: 'k',
    allowInsecureCertificate: false,
    timeoutSeconds: 30,
    isDefault: true,
    sortOrder: 0,
    createdAt: DateTime(2026, 12, 2),
    updatedAt: DateTime(2026, 12, 2),
  );

  Future<void> pump(WidgetTester tester, String localPart, String name) =>
      tester.pumpWidget(
        MaterialApp(
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: kitTheme(brightness: Brightness.light, accent: Accent.teal),
          home: Scaffold(
            body: FromSummary(
              domain: domain,
              localPart: localPart,
              displayName: name,
              onTap: () {},
            ),
          ),
        ),
      );

  testWidgets('shows the sender as recipients will see it', (tester) async {
    await pump(tester, 'lettre', 'Camille');
    expect(find.text('Camille <lettre@exemple.fr>'), findsOneWidget);
  });

  testWidgets('without an address, asks for one', (tester) async {
    await pump(tester, '', 'Camille');
    expect(find.text("Choisis l'adresse d'envoi"), findsOneWidget);
  });

  testWidgets('the label column fits "Subject" with large text', (
    tester,
  ) async {
    late double width;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(1.6)),
        child: MaterialApp(
          theme: kitTheme(brightness: Brightness.light, accent: Accent.teal),
          home: Builder(
            builder: (context) {
              width = kitLabelColumnWidth(context, ['From', 'To', 'Subject']);
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    // "Subject" at 1.6× is well over the old fixed 56 pixels.
    expect(width, greaterThan(90));
  });
}

