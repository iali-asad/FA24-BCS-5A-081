import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class FloatingText extends TextComponent {
  double elapsed = 0;
  final double duration;

  FloatingText({
    required String text,
    required Vector2 position,
    Color color = Colors.white,
    this.duration = 0.8,
  }) : super(
          text: text,
          position: position,
          textRenderer: TextPaint(
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        );

  @override
  void update(double dt) {
    super.update(dt);
    elapsed += dt;
    position.y -= 40 * dt;
    if (elapsed >= duration) {
      removeFromParent();
    }
  }
}
