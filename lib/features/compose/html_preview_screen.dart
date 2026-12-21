// MailGyver - a fork of Manymail.
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../core/html_import.dart';
import '../../l10n/app_localizations.dart';
import 'widgets/html_body_card.dart' show newEmailViewController;

/// The imported email shown full screen, as a reader will see it, with a
/// switch to the plain-text version sent alongside it.
class HtmlPreviewScreen extends StatefulWidget {
  const HtmlPreviewScreen({required this.imported, super.key});

  final ImportedHtml imported;

  @override
  State<HtmlPreviewScreen> createState() => _HtmlPreviewScreenState();
}

class _HtmlPreviewScreenState extends State<HtmlPreviewScreen> {
  late final WebViewController _controller = newEmailViewController()
    ..loadHtmlString(widget.imported.html);

  bool _showText = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        _showText
            ? AppLocalizations.of(context).textVersion
            : AppLocalizations.of(context).preview,
      ),
      actions: [
        TextButton(
          onPressed: () => setState(() => _showText = !_showText),
          child: Text(
            _showText
                ? AppLocalizations.of(context).htmlVersion
                : AppLocalizations.of(context).textVersion,
          ),
        ),
      ],
    ),
    body: _showText
        ? SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: SelectableText(widget.imported.plainText),
          )
        : WebViewWidget(controller: _controller),
  );
}
