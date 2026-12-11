import 'package:flutter/material.dart';
import '../../app/theme/colors.dart';
import '../../core/storage_manager.dart';
import '../../shared/widgets/animated_background.dart';
import '../gameplay/gameplay_screen.dart';
import '../levels/level_selection_screen.dart';
import '../endless/endless_screen.dart';
import '../rewards/daily_rewards_screen.dart';
import '../achievements/achievements_screen.dart';
import '../statistics/statistics_screen.dart';
import '../settings/settings_screen.dart';
import '../how_to_play/how_to_play_screen.dart';
import '../profile/profile_screen.dart';
import '../shop/shop_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 0.96, end: 1.04).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    int coins = StorageManager.getCoins();
    int highScore = StorageManager.getHighScore();
    int currentLevel = StorageManager.getCurrentLevel();

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: AnimatedBackgroundWidget(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Player Profile Bar
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () async {
                        await Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
                        setState(() {});
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.backgroundCard,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: AppColors.neonCyan.withOpacity(0.6)),
                        ),
                        child: const Row(
                          children: [
                            CircleAvatar(
                              radius: 12,
                              backgroundColor: AppColors.neonCyan,
                              child: Icon(Icons.person, size: 16, color: AppColors.backgroundDark),
                            ),
                            SizedBox(width: 8),
                            Text('ALI ASAD', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                          ],
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () async {
                            await Navigator.push(context, MaterialPageRoute(builder: (_) => const ShopScreen()));
                            setState(() {});
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: AppColors.backgroundCard,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: AppColors.neonYellow.withOpacity(0.6)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.monetization_on, color: AppColors.neonYellow, size: 18),
                                const SizedBox(width: 6),
                                Text('$coins', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                                const SizedBox(width: 4),
                                const Icon(Icons.add_circle, color: AppColors.neonGreen, size: 16),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.settings, color: AppColors.neonCyan, size: 26),
                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
                        ),
                      ],
                    ),
                  ],
                ),
                const Spacer(),
                // Main Animated Game Logo
                Center(
                  child: ScaleTransition(
                    scale: _scaleAnimation,
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [AppColors.neonCyan.withOpacity(0.8), Colors.transparent],
                              radius: 0.85,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.neonCyan.withOpacity(0.5),
                                blurRadius: 25,
                                spreadRadius: 4,
                              ),
                            ],
                          ),
                          child: const Icon(Icons.sports_baseball, size: 60, color: Colors.white),
                        ),
                        const SizedBox(height: 14),
                        ShaderMask(
                          shaderCallback: (bounds) => const LinearGradient(
                            colors: [AppColors.neonCyan, AppColors.neonPink, AppColors.neonYellow],
                          ).createShader(bounds),
                          child: Text(
                            'BRICK BREAKER X',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                              fontSize: 34,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 2.0,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.backgroundCard,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.neonPink.withOpacity(0.5)),
                          ),
                          child: Text(
                            'BEST SCORE: $highScore  •  LEVEL $currentLevel',
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                // Animated Main Play Button
                ScaleTransition(
                  scale: _scaleAnimation,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.neonCyan,
                      foregroundColor: AppColors.backgroundDark,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 12,
                      shadowColor: AppColors.neonCyan,
                    ),
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => GameplayScreen(levelNumber: currentLevel)),
                      );
                      setState(() {});
                    },
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.play_arrow_rounded, size: 30),
                        SizedBox(width: 8),
                        Text('PLAY CAMPAIGN', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                // Secondary Mode Cards
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.neonPink, width: 1.5),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: () async {
                          await Navigator.push(context, MaterialPageRoute(builder: (_) => const LevelSelectionScreen()));
                          setState(() {});
                        },
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.grid_view, color: AppColors.neonPink, size: 20),
                            SizedBox(width: 6),
                            Text('100 LEVELS', style: TextStyle(color: AppColors.neonPink, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.neonPurple, width: 1.5),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: () async {
                          await Navigator.push(context, MaterialPageRoute(builder: (_) => const EndlessScreen()));
                          setState(() {});
                        },
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.all_inclusive, color: AppColors.neonPurple, size: 20),
                            SizedBox(width: 6),
                            Text('ENDLESS', style: TextStyle(color: AppColors.neonPurple, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Bottom Quick Action Icons Grid
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _quickActionIcon(Icons.shopping_bag, 'Market', AppColors.neonYellow, () async {
                      await Navigator.push(context, MaterialPageRoute(builder: (_) => const ShopScreen()));
                      setState(() {});
                    }),
                    _quickActionIcon(Icons.card_giftcard, 'Rewards', AppColors.neonGreen, () async {
                      await Navigator.push(context, MaterialPageRoute(builder: (_) => const DailyRewardsScreen()));
                      setState(() {});
                    }),
                    _quickActionIcon(Icons.emoji_events, 'Awards', AppColors.neonOrange, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AchievementsScreen()))),
                    _quickActionIcon(Icons.bar_chart, 'Stats', AppColors.neonCyan, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StatisticsScreen()))),
                    _quickActionIcon(Icons.help_outline, 'Guide', AppColors.neonPink, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HowToPlayScreen()))),
                  ],
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _quickActionIcon(IconData icon, String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.backgroundCard,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: color.withOpacity(0.5)),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 6),
            Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
