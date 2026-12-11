import 'package:flutter/material.dart';
import '../../app/theme/colors.dart';
import '../home/home_screen.dart';

class GameOverDialog extends StatelessWidget {
  final int score;
  const GameOverDialog({super.key, required this.score});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.backgroundCard,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text('GAME OVER', textAlign: TextAlign.center, style: TextStyle(color: AppColors.neonPink, fontWeight: FontWeight.bold, fontSize: 24)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.sentiment_dissatisfied, color: AppColors.neonPink, size: 64),
          const SizedBox(height: 12),
          Text('Final Score: $score', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.neonCyan, foregroundColor: Colors.black),
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('TRY AGAIN', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.neonPink)),
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const HomeScreen()),
                (route) => false,
              );
            },
            child: const Text('MAIN MENU', style: TextStyle(color: AppColors.neonPink, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
