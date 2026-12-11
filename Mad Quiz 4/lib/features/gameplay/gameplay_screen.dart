import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../../game/brick_breaker_game.dart';
import '../../app/theme/colors.dart';
import '../pause/pause_dialog.dart';
import '../victory/victory_dialog.dart';
import '../game_over/game_over_dialog.dart';

class GameplayScreen extends StatefulWidget {
  final int levelNumber;
  const GameplayScreen({super.key, required this.levelNumber});

  @override
  State<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends State<GameplayScreen> {
  late BrickBreakerGame _game;

  @override
  void initState() {
    super.initState();
    _game = BrickBreakerGame(levelNumber: widget.levelNumber);
    _game.onGameEnded = (score, victory) {
      if (!mounted) return;
      if (victory) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => VictoryDialog(score: score, levelNumber: widget.levelNumber),
        );
      } else {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => GameOverDialog(score: score),
        );
      }
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: Stack(
        children: [
          GameWidget(game: _game),
          // Top HUD
          Positioned(
            top: 40,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundCard,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.neonCyan),
                  ),
                  child: Text('LEVEL ${widget.levelNumber}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundCard,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.neonYellow),
                  ),
                  child: const Text('BRICK BREAKER X', style: TextStyle(color: AppColors.neonYellow, fontWeight: FontWeight.bold, fontSize: 14)),
                ),
                IconButton(
                  icon: const Icon(Icons.pause_circle_filled, color: AppColors.neonCyan, size: 36),
                  onPressed: () {
                    _game.pauseEngine();
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (_) => PauseDialog(
                        onResume: () {
                          _game.resumeEngine();
                        },
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
