// MailGyver - a fork of Manymail.
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mailgyver/core/address_suggestions.dart';
import 'package:mailgyver/data/db/database.dart';
import 'package:mailgyver/data/models/outgoing_message.dart';
import 'package:mailgyver/data/repositories/message_repository.dart';
import 'package:mailgyver/features/compose/widgets/recipient_field.dart';
import 'package:mailgyver/kit/kit_colors.dart';
import 'package:mailgyver/kit/kit_theme.dart';
import 'package:mailgyver/l10n/app_localizations.dart';

AddressSuggestion used(String address) =>
    AddressSuggestion(address: address, source: SuggestionSource.history);

void main() {
  group('matching', () {
    final all = [
      used('jardin@exemple.org'),
      used('camille.lettre@exemple.net'),
      used('lettre@listes.exemple.fr'),
    ];

    test('a match at the start comes first, then the most recent', () {
      final found = matchSuggestions('let', all).map((s) => s.address);
      expect(found, ['lettre@listes.exemple.fr', 'camille.lettre@exemple.net']);
    });

    test('ignores case, and what is already in the field', () {
      final found = matchSuggestions(
        'LET',
        all,
        exclude: ['Lettre@listes.exemple.fr'],
      ).map((s) => s.address);
      expect(found, ['camille.lettre@exemple.net']);
    });

    test('the domain counts as a start', () {
      expect(
        matchSuggestions('listes', all).single.address,
        'lettre@listes.exemple.fr',
      );
    });

    test('nothing typed, nothing offered', () {
      expect(matchSuggestions('  ', all), isEmpty);
    });

    test('a contact matches by name', () {
      const lea = AddressSuggestion(
        address: 'lea@exemple.net',
        name: 'Léa Letellier',
        source: SuggestionSource.contacts,
      );
      expect(matchSuggestions('let', [lea]).single, lea);
    });

    test('splits around the match for highlighting', () {
      expect(splitOnMatch('Lettre@x', 'tt'), ('Le', 'tt', 're@x'));
      expect(splitOnMatch('abc', 'z'), ('abc', '', ''));
    });
  });

  test('the history lists each address once, newest first', () async {
    final db = MailGyverDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = MessageRepository(db);

    Future<void> sent(List<String> to, DateTime at, {List<String> cc = const []}) =>
        repository.insert(
          OutgoingMessage(
            status: MessageStatus.sent,
            domainSnapshot: 'exemple.fr',
            localPart: 'lettre',
            displayName: 'Camille',
            to: to,
            cc: cc,
            sentAt: at,
            createdAt: at,
            updatedAt: at,
          ),
        );

    await sent(['jardin@exemple.org'], DateTime(2026, 11, 14));
    await sent(
      ['lettre@listes.exemple.fr'],
      DateTime(2026, 12, 2),
      cc: ['Jardin@exemple.org'],
    );
    await repository.insert(
      OutgoingMessage(
        status: MessageStatus.draft,
        domainSnapshot: 'exemple.fr',
        localPart: 'lettre',
        displayName: 'Camille',
        to: const ['brouillon@exemple.fr'],
        createdAt: DateTime(2026, 12, 3),
        updatedAt: DateTime(2026, 12, 3),
      ),
    );

    final list = await repository.watchUsedAddresses().first;
    expect(list.map((u) => u.address), [
      'lettre@listes.exemple.fr',
      'Jardin@exemple.org',
    ]);
    expect(list.first.lastSent, DateTime(2026, 12, 2));
  });

  testWidgets('choosing a suggestion adds it, not the half-typed text', (
    tester,
  ) async {
    var addresses = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: kitTheme(brightness: Brightness.light, accent: Accent.teal),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => RecipientField(
              label: 'À',
              addresses: addresses,
              onChanged: (next) => setState(() => addresses = next),
              suggest: (q) => matchSuggestions(q, [
                used('lettre@listes.exemple.fr'),
              ], exclude: addresses),
            ),
          ),
        ),
      ),
    );

    await tester.showKeyboard(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'let');
    await tester.pumpAndSettle();
    expect(find.text('DÉJÀ UTILISÉES'), findsOneWidget);

    await tester.tap(find.byType(InkWell).last);
    await tester.pumpAndSettle();
    expect(addresses, ['lettre@listes.exemple.fr']);
    expect(find.text('DÉJÀ UTILISÉES'), findsNothing);
  });

  testWidgets('contacts come after the history, without repeats', (
    tester,
  ) async {
    var addresses = <String>[];
    var allowed = 0;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: kitTheme(brightness: Brightness.light, accent: Accent.teal),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => RecipientField(
              label: 'À',
              addresses: addresses,
              onChanged: (next) => setState(() => addresses = next),
              suggest: (q) => matchSuggestions(q, [
                used('lettre@listes.exemple.fr'),
              ]),
              searchMore: (q) async => const [
                AddressSuggestion(
                  address: 'lettre@listes.exemple.fr',
                  name: 'Lettre du Jardin (liste)',
                  source: SuggestionSource.contacts,
                ),
                AddressSuggestion(
                  address: 'lea@exemple.net',
                  name: 'Léa Letellier',
                  source: SuggestionSource.contacts,
                ),
              ],
              prompt: TextButton(
                onPressed: () => allowed++,
                child: const Text('Autoriser'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.showKeyboard(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'let');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();

    expect(find.text('DÉJÀ UTILISÉES'), findsOneWidget);
    expect(find.text('CONTACTS'), findsOneWidget);
    // The list address is offered once, from the history.
    expect(find.textContaining('Jardin (liste)'), findsNothing);
    expect(find.text('lea@exemple.net'), findsOneWidget);

    // The prompt can be answered without turning "let" into a chip.
    await tester.tap(find.text('Autoriser'));
    await tester.pumpAndSettle();
    expect(allowed, 1);
    expect(addresses, isEmpty);

    await tester.tap(find.text('lea@exemple.net'));
    await tester.pumpAndSettle();
    expect(addresses, ['lea@exemple.net']);
  });
}
