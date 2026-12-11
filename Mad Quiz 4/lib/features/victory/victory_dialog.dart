import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import '../../app/theme/colors.dart';
import '../home/home_screen.dart';
import '../gameplay/gameplay_screen.dart';

class VictoryDialog extends StatefulWidget {
  final int score;
  final int levelNumber;
  const VictoryDialog({super.key, required this.score, required this.levelNumber});

  @override
  State<VictoryDialog> createState() => _VictoryDialogState();
}

class _VictoryDialogState extends State<VictoryDialog> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
    _confettiController.play();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        ConfettiWidget(
          confettiController: _confettiController,
          blastDirectionality: BlastDirectionality.explosive,
          shouldLoop: false,
          colors: const [
            AppColors.neonCyan,
            AppColors.neonPink,
            AppColors.neonYellow,
            AppColors.neonGreen,
          ],
        ),
        AlertDialog(
          backgroundColor: AppColors.backgroundCard,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('VICTORY!', textAlign: TextAlign.center, style: TextStyle(color: AppColors.neonGreen, fontWeight: FontWeight.bold, fontSize: 26)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.emoji_events, color: AppColors.neonYellow, size: 68),
              const SizedBox(height: 12),
              Text('Score: ${widget.score}', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.neonGreen, foregroundColor: Colors.black),
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => GameplayScreen(levelNumber: widget.levelNumber + 1)),
                  );
                },
                child: const Text('NEXT LEVEL', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.neonCyan)),
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const HomeScreen()),
                    (route) => false,
                  );
                },
                child: const Text('MAIN MENU', style: TextStyle(color: AppColors.neonCyan, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
