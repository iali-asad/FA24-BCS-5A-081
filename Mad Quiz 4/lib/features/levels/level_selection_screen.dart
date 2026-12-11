import 'package:flutter/material.dart';
import '../../app/theme/colors.dart';
import '../../core/storage_manager.dart';
import '../gameplay/gameplay_screen.dart';

class LevelSelectionScreen extends StatelessWidget {
  const LevelSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    int unlockedLevel = StorageManager.getUnlockedLevel();

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('SELECT LEVEL (1-100)', style: TextStyle(color: AppColors.neonCyan, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 5,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: 100,
        itemBuilder: (context, index) {
          int levelNum = index + 1;
          bool isUnlocked = levelNum <= unlockedLevel;

          return GestureDetector(
            onTap: isUnlocked
                ? () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => GameplayScreen(levelNumber: levelNum),
                      ),
                    );
                  }
                : null,
            child: Container(
              decoration: BoxDecoration(
                color: isUnlocked ? AppColors.backgroundCard : AppColors.backgroundSurface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isUnlocked ? AppColors.neonCyan : Colors.grey.withOpacity(0.3),
                ),
                boxShadow: isUnlocked
                    ? [BoxShadow(color: AppColors.neonCyan.withOpacity(0.3), blurRadius: 6)]
                    : [],
              ),
              child: Center(
                child: isUnlocked
                    ? Text('$levelNum', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16))
                    : const Icon(Icons.lock, color: Colors.grey, size: 20),
              ),
            ),
          );
        },
      ),
    );
  }
}
