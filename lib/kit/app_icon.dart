// MailGyver - a fork of Manymail.
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

import 'package:flutter/material.dart';

/// The app's line icon (the @ with its mullet), drawn in the text colour.
///
/// Same drawing as branding/arcticons/mailgyver.svg, on its 48 × 48 grid:
/// change the two together.
class AppLineIcon extends StatelessWidget {
  const AppLineIcon({this.size = 40, this.strokeWidth = 1.4, super.key});

  final double size;

  /// In units of the 48-wide grid.
  final double strokeWidth;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: _IconPainter(
        IconTheme.of(context).color ??
            Theme.of(context).colorScheme.onSurface,
        strokeWidth,
      ),
    ),
  );
}

const List<String> _paths = [
  'M30 20 V29 A3 3 0 0 0 36 29 V26 A12 12 0 0 0 35.62 23',
  'M12.38 23 A12 12 0 0 0 30.9 35.8',
  'M12.38 23 C9.5 21.5 9 15 13 11.5 C16 8.8 19.5 7.6 22 8.2 C23 8.5 23.6 9 24 '
      '9.8 C24.4 9 25 8.5 26 8.2 C28.5 7.6 32 8.8 35 11.5 C39 15 38.5 21.5 '
      '35.62 23',
  'M24 14.4 C22.8 12.9 20.2 12.2 17.6 12.8 C14.6 13.6 13.4 17 13.4 21.2 C13.2 '
      '22.2 12.9 22.7 12.38 23',
  'M24 14.4 C25.2 12.9 27.8 12.2 30.4 12.8 C33.4 13.6 34.6 17 34.6 21.2 C34.8 '
      '22.2 35.1 22.7 35.62 23',
  'M12.6 29.5 C11 34.5 10.5 39 7.5 43 C9.6 43.2 11.2 42.7 12.4 41.6 C12.3 43.2 '
      '12.8 44.4 13.8 45.4',
  'M35.4 29.5 C37 34.5 37.5 39 40.5 43 C38.4 43.2 36.8 42.7 35.6 41.6 C35.7 '
      '43.2 35.2 44.4 34.2 45.4',
  'M13.8 45.4 C18.5 42.2 29.5 42.2 34.2 45.4',
];

class _IconPainter extends CustomPainter {
  _IconPainter(this.color, this.strokeWidth);

  final Color color;
  final double strokeWidth;

  static final List<Path> _drawing = [
    Path()..addOval(Rect.fromCircle(center: const Offset(24, 26), radius: 6)),
    for (final d in _paths) parseSvgPath(d),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;
    canvas
      ..save()
      ..scale(size.width / 48, size.height / 48);
    for (final path in _drawing) {
      canvas.drawPath(path, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_IconPainter old) =>
      old.color != color || old.strokeWidth != strokeWidth;
}

/// Reads the absolute SVG path commands the icon uses: M, L, H, V, C, A, Z.
@visibleForTesting
Path parseSvgPath(String d) {
  final tokens = RegExp(
    r'[A-Za-z]|-?\d*\.?\d+',
  ).allMatches(d).map((m) => m.group(0)!).toList();
  final path = Path();
  var i = 0;
  var x = 0.0;
  var y = 0.0;
  double n() => double.parse(tokens[i++]);
  String? command;
  while (i < tokens.length) {
    if (RegExp('[A-Za-z]').hasMatch(tokens[i])) command = tokens[i++];
    switch (command) {
      case 'M':
        x = n();
        y = n();
        path.moveTo(x, y);
        command = 'L';
      case 'L':
        x = n();
        y = n();
        path.lineTo(x, y);
      case 'H':
        x = n();
        path.lineTo(x, y);
      case 'V':
        y = n();
        path.lineTo(x, y);
      case 'C':
        final x1 = n(), y1 = n(), x2 = n(), y2 = n();
        x = n();
        y = n();
        path.cubicTo(x1, y1, x2, y2, x, y);
      case 'A':
        final rx = n(), ry = n();
        final rotation = n();
        final largeArc = n() != 0;
        final sweep = n() != 0;
        x = n();
        y = n();
        path.arcToPoint(
          Offset(x, y),
          radius: Radius.elliptical(rx, ry),
          rotation: rotation,
          largeArc: largeArc,
          // SVG's positive sweep runs clockwise on a screen, as Flutter's does.
          clockwise: sweep,
        );
      case 'Z':
        path.close();
      default:
        throw FormatException('Unsupported path command', d);
    }
  }
  return path;
}
