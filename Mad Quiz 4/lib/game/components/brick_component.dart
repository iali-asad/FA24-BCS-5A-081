import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../../app/theme/colors.dart';
import '../brick_breaker_game.dart';

class BrickComponent extends RectangleComponent with HasGameReference<BrickBreakerGame> {
  int health;
  int type;
  final int gridRow;
  final int gridCol;

  BrickComponent({
    required Vector2 position,
    required Vector2 size,
    required this.health,
    required this.type,
    required this.gridRow,
    required this.gridCol,
  }) : super(position: position, size: size);

  Color get color {
    switch (type) {
      case 2:
        return AppColors.brickArmored;
      case 3:
        return AppColors.neonOrange;
      case 4:
        return AppColors.neonRed;
      case 5:
        return AppColors.neonPurple;
      case 6:
        return AppColors.neonYellow;
      case 7:
        return AppColors.neonGreen;
      default:
        // Pick vibrant color based on row and health
        int index = (gridRow + health) % AppColors.brickPalette.length;
        return AppColors.brickPalette[index];
    }
  }

  @override
  void render(Canvas canvas) {
    final rect = RRect.fromRectAndRadius(size.toRect(), const Radius.circular(6));

    // Base Fill
    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawRRect(rect, fillPaint);

    // Bevel 3D highlight
    final highlightPaint = Paint()
      ..color = Colors.white.withOpacity(0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    canvas.drawRRect(rect, highlightPaint);

    // Health Number
    final textPainter = TextPainter(
      text: TextSpan(
        text: '$health',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.bold,
          shadows: [Shadow(color: Colors.black, blurRadius: 4)],
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset((size.x - textPainter.width) / 2, (size.y - textPainter.height) / 2),
    );
  }

  void hit(int damage) {
    health -= damage;
    if (health <= 0) {
      game.destroyBrick(this);
    }
  }
}
