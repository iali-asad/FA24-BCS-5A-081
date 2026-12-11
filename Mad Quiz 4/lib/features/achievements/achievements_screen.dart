import 'package:flutter/material.dart';
import '../../app/theme/colors.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final achievements = [
      {'title': 'First Brick', 'desc': 'Destroy your first brick', 'progress': '1/1', 'done': true},
      {'title': 'Brick Master', 'desc': 'Destroy 500 bricks', 'progress': '340/500', 'done': false},
      {'title': 'High Roller', 'desc': 'Score over 10,000 points', 'progress': '4500/10000', 'done': false},
      {'title': 'Campaign Hero', 'desc': 'Complete all 100 levels', 'progress': '12/100', 'done': false},
    ];

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('ACHIEVEMENTS', style: TextStyle(color: AppColors.neonCyan, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: achievements.length,
        itemBuilder: (context, index) {
          final ach = achievements[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.backgroundCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: (ach['done'] as bool) ? AppColors.neonGreen : AppColors.neonCyan.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(
                  (ach['done'] as bool) ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: (ach['done'] as bool) ? AppColors.neonGreen : AppColors.neonCyan,
                  size: 28,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(ach['title'] as String, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 4),
                      Text(ach['desc'] as String, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                    ],
                  ),
                ),
                Text(ach['progress'] as String, style: const TextStyle(color: AppColors.neonCyan, fontWeight: FontWeight.bold)),
              ],
            ),
          );
        },
      ),
    );
  }
}
