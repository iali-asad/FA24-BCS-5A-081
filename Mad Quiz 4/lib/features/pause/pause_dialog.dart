import 'package:flutter/material.dart';
import '../../app/theme/colors.dart';
import '../home/home_screen.dart';

class PauseDialog extends StatelessWidget {
  final VoidCallback? onResume;
  const PauseDialog({super.key, this.onResume});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.backgroundCard,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('GAME PAUSED', textAlign: TextAlign.center, style: TextStyle(color: AppColors.neonCyan, fontWeight: FontWeight.bold, fontSize: 24)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.pause_circle_outline, color: AppColors.neonCyan, size: 64),
          const SizedBox(height: 16),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.neonCyan, foregroundColor: Colors.black, minimumSize: const Size.fromHeight(42)),
            onPressed: () {
              Navigator.pop(context);
              if (onResume != null) {
                onResume!();
              }
            },
            child: const Text('RESUME GAME', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.neonPink), minimumSize: const Size.fromHeight(42)),
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const HomeScreen()),
                (route) => false,
              );
            },
            child: const Text('QUIT TO MAIN MENU', style: TextStyle(color: AppColors.neonPink, fontWeight: FontWeight.bold, fontSize: 14)),
          ),
        ],
      ),
    );
  }
}
