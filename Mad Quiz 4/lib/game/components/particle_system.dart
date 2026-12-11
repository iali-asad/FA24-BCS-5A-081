import 'dart:math';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../../app/theme/colors.dart';

class BrickParticle extends PositionComponent {
  Vector2 velocity;
  Color color;
  double lifespan;
  double age = 0;
  double radius;

  BrickParticle({
    required Vector2 position,
    required this.velocity,
    required this.color,
    this.lifespan = 0.5,
    this.radius = 3.0,
  }) : super(position: position);

  @override
  void update(double dt) {
    super.update(dt);
    age += dt;
    position += velocity * dt;
    if (age >= lifespan) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    double progress = (1.0 - (age / lifespan)).clamp(0.0, 1.0);
    final paint = Paint()
      ..color = color.withOpacity(progress)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset.zero, radius * progress, paint);
  }

  static void spawnBurst(Component parent, Vector2 origin, Color baseColor, {int count = 18}) {
    final random = Random();
    for (int i = 0; i < count; i++) {
      double angle = random.nextDouble() * 2 * pi;
      double speed = 140 + random.nextDouble() * 240;
      Vector2 vel = Vector2(cos(angle), sin(angle)) * speed;

      // Pick vibrant colorful neon particle
      Color particleColor = (i % 2 == 0)
          ? baseColor
          : AppColors.brickPalette[random.nextInt(AppColors.brickPalette.length)];

      parent.add(BrickParticle(
        position: origin.clone(),
        velocity: vel,
        color: particleColor,
        lifespan: 0.45 + random.nextDouble() * 0.35,
        radius: 2.5 + random.nextDouble() * 3.5,
      ));
    }
    parent.add(ShockwaveRing(position: origin, color: baseColor));
  }
}

class ShockwaveRing extends PositionComponent {
  Color color;
  double maxRadius;
  double radius = 4;
  double duration = 0.38;
  double elapsed = 0;

  ShockwaveRing({
    required Vector2 position,
    required this.color,
    this.maxRadius = 40,
  }) : super(position: position);

  @override
  void update(double dt) {
    super.update(dt);
    elapsed += dt;
    double progress = (elapsed / duration).clamp(0.0, 1.0);
    radius = 4 + (maxRadius - 4) * progress;
    if (elapsed >= duration) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    double alpha = (1.0 - (elapsed / duration)).clamp(0.0, 1.0);
    final paint = Paint()
      ..color = color.withOpacity(alpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;
    canvas.drawCircle(Offset.zero, radius, paint);
  }
}
