import 'package:flutter/material.dart';
import '../../app/theme/colors.dart';
import '../../core/storage_manager.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    int highScore = StorageManager.getHighScore();
    int currentLevel = StorageManager.getCurrentLevel();

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('PLAYER PROFILE', style: TextStyle(color: AppColors.neonCyan, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 50,
              backgroundColor: AppColors.neonCyan,
              child: Icon(Icons.person, size: 60, color: AppColors.backgroundDark),
            ),
            const SizedBox(height: 16),
            const Text('ALI ASAD', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
            const Text('Developer & Elite Arcade Player', style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.backgroundCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.neonCyan.withOpacity(0.5)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    children: [
                      const Text('HIGH SCORE', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                      const SizedBox(height: 4),
                      Text('$highScore', style: const TextStyle(color: AppColors.neonYellow, fontWeight: FontWeight.bold, fontSize: 18)),
                    ],
                  ),
                  Column(
                    children: [
                      const Text('LEVEL', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                      const SizedBox(height: 4),
                      Text('$currentLevel', style: const TextStyle(color: AppColors.neonCyan, fontWeight: FontWeight.bold, fontSize: 18)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
