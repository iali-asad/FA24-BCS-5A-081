import 'dart:math';
import 'package:flutter/material.dart';
import '../../app/theme/colors.dart';

class AnimatedBackgroundWidget extends StatefulWidget {
  final Widget child;
  const AnimatedBackgroundWidget({super.key, required this.child});

  @override
  State<AnimatedBackgroundWidget> createState() => _AnimatedBackgroundWidgetState();
}

class _AnimatedBackgroundWidgetState extends State<AnimatedBackgroundWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Stack(
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF050814), Color(0xFF0E162B), Color(0xFF050814)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
            CustomPaint(
              painter: _ParticleBackgroundPainter(_controller.value),
              size: Size.infinite,
            ),
            widget.child,
          ],
        );
      },
    );
  }
}

class _ParticleBackgroundPainter extends CustomPainter {
  final double progress;
  _ParticleBackgroundPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final random = Random(42);
    final colors = [
      AppColors.neonCyan.withOpacity(0.25),
      AppColors.neonPink.withOpacity(0.25),
      AppColors.neonPurple.withOpacity(0.2),
    ];

    for (int i = 0; i < 25; i++) {
      double baseX = random.nextDouble() * size.width;
      double baseY = random.nextDouble() * size.height;
      double radius = 2 + random.nextDouble() * 4;

      // Drifting offset based on animation progress
      double dy = (baseY - (progress * size.height * 0.5)) % size.height;
      if (dy < 0) dy += size.height;

      final paint = Paint()
        ..color = colors[i % colors.length]
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 1.5);

      canvas.drawCircle(Offset(baseX, dy), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ParticleBackgroundPainter oldDelegate) => true;
}
