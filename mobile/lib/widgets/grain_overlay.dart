import 'dart:math';

import 'package:flutter/material.dart';
import 'package:noir/theme/app_theme.dart';

class GrainOverlay extends StatelessWidget {
  const GrainOverlay({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        child,
        const Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _GrainPainter(),
            ),
          ),
        ),
      ],
    );
  }
}

class _GrainPainter extends CustomPainter {
  const _GrainPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Random random = Random(7331);
    final Paint paint = Paint()
      ..color = AppTheme.white.withValues(alpha: 0.015)
      ..strokeWidth = 1;

    final int points = (size.width * size.height * 0.01).toInt();
    for (int i = 0; i < points; i++) {
      final double dx = random.nextDouble() * size.width;
      final double dy = random.nextDouble() * size.height;
      canvas.drawRect(Rect.fromLTWH(dx, dy, 1, 1), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
