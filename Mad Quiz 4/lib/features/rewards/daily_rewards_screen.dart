import 'package:flutter/material.dart';
import '../../app/theme/colors.dart';
import '../../core/storage_manager.dart';

class DailyRewardsScreen extends StatefulWidget {
  const DailyRewardsScreen({super.key});

  @override
  State<DailyRewardsScreen> createState() => _DailyRewardsScreenState();
}

class _DailyRewardsScreenState extends State<DailyRewardsScreen> {
  int streak = StorageManager.getDailyStreak();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('DAILY REWARDS', style: TextStyle(color: AppColors.neonYellow, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text('Current Streak: $streak Days', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.5,
                ),
                itemCount: 7,
                itemBuilder: (context, index) {
                  int day = index + 1;
                  int coins = day * 50;
                  bool claimed = day <= streak;

                  return Container(
                    decoration: BoxDecoration(
                      color: AppColors.backgroundCard,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: claimed ? AppColors.neonGreen : AppColors.neonYellow),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('DAY $day', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.monetization_on, color: AppColors.neonYellow, size: 16),
                            const SizedBox(width: 4),
                            Text('+$coins', style: const TextStyle(color: AppColors.neonYellow, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(claimed ? 'CLAIMED' : 'AVAILABLE', style: TextStyle(color: claimed ? AppColors.neonGreen : AppColors.textSecondary, fontSize: 12)),
                      ],
                    ),
                  );
                },
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.neonYellow, foregroundColor: Colors.black),
              onPressed: () {
                setState(() {
                  streak++;
                  StorageManager.setDailyStreak(streak);
                  StorageManager.setCoins(StorageManager.getCoins() + streak * 50);
                });
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Reward Claimed Successfully!')));
              },
              child: const Text('CLAIM TODAY\'S REWARD', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
