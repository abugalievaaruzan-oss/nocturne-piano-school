import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Декоративная полоска клавиатуры рояля (CustomPainter).
/// Сама подстраивается под ширину экрана — переполнения быть не может.
class PianoKeysStrip extends StatelessWidget {
  const PianoKeysStrip({super.key, this.height = 28});

  final double height;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: _KeysPainter(isDark: isDark)),
    );
  }
}

class _KeysPainter extends CustomPainter {
  const _KeysPainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    const keyWidth = 16.0;
    final whiteCount = (size.width / keyWidth).ceil();

    final whitePaint = Paint()..color = isDark ? AppColors.ivory : AppColors.paper;
    final border = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final blackPaint = Paint()..color = AppColors.ink;
    final accentPaint = Paint()..color = AppColors.bordeaux;

    canvas.save();
    canvas.clipRect(Offset.zero & size);

    for (var i = 0; i < whiteCount; i++) {
      final rect = Rect.fromLTWH(i * keyWidth, 0, keyWidth, size.height);
      canvas.drawRect(rect, whitePaint);
      canvas.drawRect(rect, border);
    }

    // Чёрные клавиши после C, D, F, G, A (нет после E и B).
    for (var i = 0; i < whiteCount; i++) {
      final pos = i % 7;
      if (pos == 2 || pos == 6) continue;
      final isAccent = pos == 3 && (i ~/ 7).isEven;
      canvas.drawRect(
        Rect.fromLTWH(
          (i + 1) * keyWidth - keyWidth * 0.3,
          0,
          keyWidth * 0.6,
          size.height * 0.62,
        ),
        isAccent ? accentPaint : blackPaint,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_KeysPainter oldDelegate) => oldDelegate.isDark != isDark;
}
