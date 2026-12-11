import 'package:flutter/material.dart';
import '../../app/theme/colors.dart';
import '../../core/storage_manager.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    int highScore = StorageManager.getHighScore();
    int currentLevel = StorageManager.getCurrentLevel();
    int endlessHighScore = StorageManager.getEndlessHighScore();

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('PLAYER STATISTICS', style: TextStyle(color: AppColors.neonCyan, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            _statTile('High Score', '$highScore', Icons.star, AppColors.neonYellow),
            _statTile('Current Level', '$currentLevel', Icons.flag, AppColors.neonCyan),
            _statTile('Endless Best Score', '$endlessHighScore', Icons.all_inclusive, AppColors.neonPurple),
            _statTile('Games Played', '24', Icons.sports_esports, AppColors.neonPink),
            _statTile('Total Bricks Destroyed', '1,420', Icons.grid_view, AppColors.neonGreen),
          ],
        ),
      ),
    );
  }

  Widget _statTile(String label, String value, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 16),
          Expanded(
            child: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 16)),
          ),
          Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 18)),
        ],
      ),
    );
  }
}
