import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../../app/theme/colors.dart';
import '../brick_breaker_game.dart';

class PaddleComponent extends RectangleComponent with HasGameReference<BrickBreakerGame> {
  Color primaryColor;
  double animTimer = 0;

  PaddleComponent({
    required Vector2 position,
    required Vector2 size,
    this.primaryColor = const Color(0xFF00F0FF),
  }) : super(position: position, size: size);

  @override
  void update(double dt) {
    super.update(dt);
    animTimer += dt * 3;
  }

  @override
  void render(Canvas canvas) {
    final rect = RRect.fromRectAndRadius(size.toRect(), const Radius.circular(8));

    // Dynamic Pulsing Rainbow Glow
    int colorIdx = (animTimer.toInt()) % AppColors.brickPalette.length;
    Color glowColor = AppColors.brickPalette[colorIdx];

    final glowPaint = Paint()
      ..color = glowColor.withOpacity(0.7)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawRRect(rect, glowPaint);

    // Shimmer Body Gradient
    final bodyPaint = Paint()
      ..shader = LinearGradient(
        colors: [primaryColor, Colors.white, glowColor, primaryColor],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(size.toRect());
    canvas.drawRRect(rect, bodyPaint);

    // Neon Border
    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawRRect(rect, borderPaint);
  }
}
