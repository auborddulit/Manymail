// MailGyver - a fork of Manymail.
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.


import 'dart:convert';

import 'package:html/dom.dart';
import 'package:html/parser.dart' as html_parser;

/// A ready-made HTML email, such as a newsletter, read from a file.
///
/// The HTML is sent exactly as written: this class only reads it, to fill in
/// the subject, build the plain-text alternative, and spot images that will
/// not show up.
class ImportedHtml {
  ImportedHtml._({
    required this.html,
    required this.title,
    required this.plainText,
    required this.onlineImages,
    required this.brokenImages,
  });

  /// Reads [html]. Throws [HtmlImportException] when it is too large or
  /// not an HTML document.
  factory ImportedHtml.parse(String html) {
    if (utf8.encode(html).length > maxBytes) {
      throw const HtmlImportException(
        'This file is larger than 5 MB.',
        HtmlImportProblem.tooLarge,
      );
    }
    final document = html_parser.parse(html);
    final body = document.body;
    final looksLikeHtml = RegExp(
      r'<(html|body|table|div|p)[\s>]',
      caseSensitive: false,
    ).hasMatch(html);
    if (body == null || !looksLikeHtml) {
      throw const HtmlImportException(
        'This file is not an HTML page.',
        HtmlImportProblem.notHtml,
      );
    }

    var online = 0;
    var broken = 0;
    for (final image in document.querySelectorAll('img')) {
      final src = image.attributes['src']?.trim() ?? '';
      if (src.startsWith('https://')) {
        online++;
      } else {
        // http:// is blocked by most mail apps; a relative path or a file on
        // this phone does not exist for the recipient.
        broken++;
      }
    }

    final title = document.querySelector('title')?.text.trim() ?? '';
    return ImportedHtml._(
      html: html,
      title: title.replaceAll(RegExp(r'\s+'), ' '),
      plainText: htmlToPlainText(document),
      onlineImages: online,
      brokenImages: broken,
    );
  }

  /// Past this, a mail is likely to be refused or clipped anyway.
  static const int maxBytes = 5 * 1024 * 1024;

  final String html;

  /// The document's `<title>`, suggested as the subject. May be empty.
  final String title;

  /// The text alternative sent alongside the HTML.
  final String plainText;

  /// Images that will load for the recipient (https links).
  final int onlineImages;

  /// Images that will not: http, relative paths, local files.
  final int brokenImages;

  int get sizeBytes => utf8.encode(html).length;
}

/// Elements whose content never shows as text.
const _hidden = {'head', 'style', 'script', 'title', 'template', 'noscript'};

/// Elements that start a new line in the text version.
const _blocks = {
  'p', 'div', 'table', 'tr', 'ul', 'ol', 'li', 'blockquote', 'section',
  'article', 'header', 'footer', 'h1', 'h2', 'h3', 'h4', 'h5', 'h6', 'hr',
  'center', 'pre',
};

/// The plain-text version of an HTML email.
///
/// Links are written out in brackets after their text, images become their
/// description, hidden preheader text is left out, and spacing is tidied to
/// at most one blank line.
String htmlToPlainText(Document document) {
  final out = StringBuffer();

  void walk(Node node) {
    if (node is Text) {
      out.write(node.text.replaceAll(RegExp(r'\s+'), ' '));
      return;
    }
    if (node is! Element) return;
    final tag = node.localName ?? '';
    if (_hidden.contains(tag)) return;
    final style = (node.attributes['style'] ?? '').replaceAll(' ', '');
    if (style.contains('display:none')) return;

    switch (tag) {
      case 'br':
        out.write('\n');
        return;
      case 'img':
        final alt = node.attributes['alt']?.trim() ?? '';
        if (alt.isNotEmpty) out.write('[$alt]');
        return;
      case 'td' || 'th':
        out.write(' ');
    }

    final block = _blocks.contains(tag);
    if (block) out.write('\n');
    if (tag == 'li') out.write('- ');
    for (final child in node.nodes) {
      walk(child);
    }
    if (tag == 'a') {
      final href = node.attributes['href']?.trim() ?? '';
      final text = node.text.trim();
      final isWeb = href.startsWith('http://') || href.startsWith('https://');
      final isMail = href.startsWith('mailto:');
      final target = isMail ? href.substring(7) : href;
      if ((isWeb || isMail) && target != text && text.isNotEmpty) {
        out.write(' ($target)');
      } else if ((isWeb || isMail) && text.isEmpty) {
        // A linked image: its description is already written, so the link
        // goes after it, like any other.
        final linksImage = node.querySelector('img') != null;
        out.write(linksImage ? ' ($target)' : target);
      }
    }
    if (block) out.write('\n');
  }

  final body = document.body;
  if (body != null) walk(body);

  return out
      .toString()
      .split('\n')
      .map((line) => line.trim().replaceAll(RegExp(r' {2,}'), ' '))
      .join('\n')
      .replaceAll(RegExp(r'\n{3,}'), '\n\n')
      .trim();
}

/// Why a file could not be used as an HTML email.
enum HtmlImportProblem { tooLarge, notHtml }

/// A file that cannot be used as an HTML email. Still a [FormatException],
/// with an English [message] for logs; the screen says it from [problem].
class HtmlImportException extends FormatException {
  const HtmlImportException(super.message, this.problem);

  final HtmlImportProblem problem;
}
