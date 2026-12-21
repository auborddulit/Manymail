// MailGyver - a fork of Manymail.
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import 'package:enough_mail/enough_mail.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mailgyver/core/html_import.dart';
import 'package:mailgyver/data/models/outgoing_message.dart';
import 'package:mailgyver/smtp/message_composer.dart';

/// A newsletter built the way email tools build them: tables, inline styles,
/// a hidden preheader, online images.
const _letter = '''
<!DOCTYPE html>
<html lang="fr"><head><meta charset="utf-8">
<title>Les nouvelles
  de décembre</title>
<style>p{margin:0}</style></head>
<body>
<div style="display: none; max-height:0">Texte d'aperçu caché</div>
<table><tr><td><h1>La lettre</h1></td></tr>
<tr><td><a href="https://example.org/post/1"><img src="https://cdn.example.org/a.webp" alt="Une cuve"></a></td></tr>
<tr><td><p>Bonjour,<br>voici les nouvelles.</p>
<p><a href="https://example.org/post/1">Voir le message</a> ·
<a href="https://example.org">https://example.org</a></p>
<img src="images/logo.png" alt="">
<img src="http://old.example.org/b.png" alt="Vieux logo">
<ul><li>Un</li><li>Deux</li></ul>
<p>Écris à <a href="mailto:lettre@example.org">nous</a>.</p>
</td></tr></table>
</body></html>
''';

void main() {
  final imported = ImportedHtml.parse(_letter);

  test('the title becomes a one-line subject', () {
    expect(imported.title, 'Les nouvelles de décembre');
  });

  test('only https images count as reaching the reader', () {
    expect(imported.onlineImages, 1);
    expect(imported.brokenImages, 2);
  });

  group('text version', () {
    final text = imported.plainText;

    test('leaves out the head and the hidden preheader', () {
      expect(text, isNot(contains('margin')));
      expect(text, isNot(contains('caché')));
      expect(text, isNot(contains('Les nouvelles')));
    });

    test('writes links out after their text, once', () {
      expect(text, contains('Voir le message (https://example.org/post/1)'));
      expect(text, contains('https://example.org\n'), reason: 'no repeat');
      expect(text, contains('nous (lettre@example.org)'));
    });

    test('describes images and keeps line breaks and lists', () {
      expect(text, contains('[Une cuve] (https://example.org/post/1)'));
      expect(text, contains('Bonjour,\nvoici les nouvelles.'));
      expect(text, contains('- Un\n'));
      expect(text, isNot(contains('\n\n\n')));
    });
  });

  test('a file that is not HTML is refused', () {
    expect(
      () => ImportedHtml.parse('juste du texte'),
      throwsFormatException,
    );
  });

  test('the HTML goes out unchanged, with the text beside it', () async {
    final now = DateTime.now();
    final message = OutgoingMessage(
      status: MessageStatus.draft,
      localPart: 'lettre',
      displayName: 'La lettre',
      domainSnapshot: 'example.org',
      to: const ['abonne@example.net'],
      subject: imported.title,
      isHtml: true,
      bodyHtml: imported.html,
      bodyPlain: imported.plainText,
      createdAt: now,
      updatedAt: now,
    );
    expect(message.isRawHtml, isTrue);

    final built = await const MessageComposer().build(message);
    final parsed = MimeMessage.parseFromText(built.mime);
    expect(parsed.mediaType.sub, MediaSubtype.multipartAlternative);
    // Mail uses CRLF line endings; the content is otherwise untouched.
    final html = parsed.decodeTextHtmlPart()?.replaceAll('\r\n', '\n');
    expect(html?.trimRight(), _letter.trimRight());
    expect(
      parsed.decodeTextPlainPart()?.replaceAll('\r\n', '\n').trim(),
      imported.plainText,
    );
  });
}
