import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../../app/theme/colors.dart';
import '../brick_breaker_game.dart';

class BallComponent extends CircleComponent with HasGameReference<BrickBreakerGame> {
  Vector2 velocity;
  bool isMoving = false;
  Color ballColor;
  double colorAnimPhase = 0;

  BallComponent({
    required Vector2 position,
    required this.velocity,
    this.ballColor = const Color(0xFF00F0FF),
  }) : super(
          position: position,
          radius: 9.0,
          paint: Paint()
            ..color = ballColor
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
        );

  @override
  void update(double dt) {
    super.update(dt);
    colorAnimPhase += dt * 4;
  }

  @override
  void render(Canvas canvas) {
    // Shifting rainbow glow aura
    int colorIdx = (colorAnimPhase.toInt()) % AppColors.brickPalette.length;
    Color shiftColor = AppColors.brickPalette[colorIdx];

    final glowPaint = Paint()
      ..color = shiftColor.withOpacity(0.65)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(Offset(radius, radius), radius + 4, glowPaint);

    final coreGlow = Paint()
      ..color = ballColor.withOpacity(0.9)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawCircle(Offset(radius, radius), radius + 1, coreGlow);

    final corePaint = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(radius, radius), radius, corePaint);
  }

  void launch(Vector2 angleVector) {
    velocity = angleVector.normalized() * 580;
    isMoving = true;
  }
}
