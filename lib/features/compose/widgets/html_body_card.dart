// MailGyver - a fork of Manymail.
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../core/html_import.dart';
import '../../../data/models/message_attachment.dart' show formatBytes;

/// Stands in for the editor when the body is an imported HTML file.
///
/// The HTML is not editable here: it is sent exactly as designed, so the card
/// shows what it is and offers to preview, replace or remove it.
class HtmlBodyCard extends StatelessWidget {
  const HtmlBodyCard({
    required this.imported,
    required this.onPreview,
    required this.onReplace,
    required this.onRemove,
    this.fileName,
    super.key,
  });

  final ImportedHtml imported;

  /// Known right after an import; a reopened draft only has the HTML.
  final String? fileName;

  final VoidCallback onPreview;
  final VoidCallback onReplace;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final images = imported.onlineImages;
    final details = [
      formatBytes(imported.sizeBytes),
      if (images > 0) '$images online image${images == 1 ? '' : 's'}',
    ].join(' · ');

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'HTML EMAIL',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.primary,
                letterSpacing: 0.4,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              fileName ??
                  (imported.title.isEmpty ? 'HTML file' : imported.title),
              style: theme.textTheme.titleSmall,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            Text(details, style: theme.textTheme.bodySmall),
            if (imported.brokenImages > 0)
              Text(
                '${imported.brokenImages} image'
                '${imported.brokenImages == 1 ? '' : 's'} will not show: '
                'only https:// links reach your readers.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: onPreview,
              child: _Thumbnail(html: imported.html),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                FilledButton.tonal(
                  onPressed: onPreview,
                  child: const Text('Preview'),
                ),
                OutlinedButton(
                  onPressed: onReplace,
                  child: const Text('Replace'),
                ),
                TextButton(
                  onPressed: onRemove,
                  style: TextButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                  ),
                  child: const Text('Remove'),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'The text cannot be edited here: fix the file, then Replace.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The top of the email, shrunk, so it can be recognised at a glance.
class _Thumbnail extends StatefulWidget {
  const _Thumbnail({required this.html});

  final String html;

  @override
  State<_Thumbnail> createState() => _ThumbnailState();
}

class _ThumbnailState extends State<_Thumbnail> {
  late final WebViewController _controller = newEmailViewController()
    ..loadHtmlString(_shrunk(widget.html));

  @override
  void didUpdateWidget(_Thumbnail old) {
    super.didUpdateWidget(old);
    if (old.html != widget.html) {
      _controller.loadHtmlString(_shrunk(widget.html));
    }
  }

  /// Scales the whole page down; Android's web engine honours CSS zoom.
  static String _shrunk(String html) =>
      '<style>html{zoom:0.42;overflow:hidden}</style>$html';

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(8),
    child: SizedBox(
      height: 150,
      width: double.infinity,
      // Taps open the full preview instead of following links in here.
      child: IgnorePointer(child: WebViewWidget(controller: _controller)),
    ),
  );
}

/// A web view for showing an email: no JavaScript, as in mail apps, and no
/// following links away from it.
WebViewController newEmailViewController() => WebViewController()
  ..setJavaScriptMode(JavaScriptMode.disabled)
  ..setNavigationDelegate(
    NavigationDelegate(
      onNavigationRequest: (request) =>
          request.url.startsWith('data:') || request.url == 'about:blank'
          ? NavigationDecision.navigate
          : NavigationDecision.prevent,
    ),
  );
