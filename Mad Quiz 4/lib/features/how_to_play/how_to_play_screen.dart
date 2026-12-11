import 'package:flutter/material.dart';
import '../../app/theme/colors.dart';

class HowToPlayScreen extends StatelessWidget {
  const HowToPlayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('HOW TO PLAY', style: TextStyle(color: AppColors.neonCyan, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: const Padding(
        padding: EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('1. AIM & SHOOT', style: TextStyle(color: AppColors.neonCyan, fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text('Drag your finger anywhere on the screen to adjust your aiming trajectory. Release to launch balls upward.', style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
              SizedBox(height: 20),
              Text('2. DESTROY BRICKS', style: TextStyle(color: AppColors.neonPink, fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text('Every brick has a number representing its remaining health. Hitting bricks reduces their health. When health reaches zero, the brick is destroyed.', style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
              SizedBox(height: 20),
              Text('3. POWER-UPS & SPECIALS', style: TextStyle(color: AppColors.neonYellow, fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text('Collect power-ups like Multi-Ball, Bombs, and Lasers to demolish complex brick arrangements and conquer all 100 levels!', style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
            ],
          ),
        ),
      ),
    );
  }
}
