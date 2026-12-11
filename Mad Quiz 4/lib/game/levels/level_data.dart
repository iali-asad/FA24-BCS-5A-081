import 'dart:math';
import '../../models/level_model.dart';

class LevelData {
  static List<LevelModel> generate100Levels() {
    List<LevelModel> levels = [];
    final random = Random(42);

    for (int i = 1; i <= 100; i++) {
      int tier = 1;
      if (i > 10) tier = 2;
      if (i > 25) tier = 3;
      if (i > 50) tier = 4;
      if (i > 75) tier = 5;
      if (i > 90) tier = 6;

      List<BrickConfig> bricks = [];
      int rows = 3 + (i ~/ 18).clamp(0, 4); // 3 rows for Level 1, up to 7 rows for high levels
      int cols = 7;

      // Base health scales smoothly from easy (Level 1: 1-2 HP) to hardest (Level 100: 50+ HP)
      int baseHealth = (i * 0.5).round().clamp(1, 60);

      int shapeType = i % 10;

      for (int r = 0; r < rows; r++) {
        for (int c = 0; c < cols; c++) {
          bool include = false;

          if (i <= 5) { // First 5 levels are clean simple rows for beginner onboarding
            include = true;
          } else {
            switch (shapeType) {
              case 0: // Pyramid
                include = c >= (3 - r) && c <= (3 + r) && r <= 4;
                break;

              case 1: // Diamond
                include = (r - 2).abs() + (c - 3).abs() <= 2;
                break;

              case 2: // Heart
                if (r == 0) {
                  include = (c == 1 || c == 2 || c == 4 || c == 5);
                } else if (r == 1 || r == 2) {
                  include = true;
                } else if (r == 3) {
                  include = c >= 1 && c <= 5;
                } else if (r == 4) {
                  include = c == 3;
                }
                break;

              case 3: // Ring / Circle
                int distSq = (r - 2) * (r - 2) + (c - 3) * (c - 3);
                include = distSq >= 2 && distSq <= 6;
                break;

              case 4: // Cross / Plus
                include = (r == 2) || (c == 3);
                break;

              case 5: // Checkerboard
                include = (r + c) % 2 == 0;
                break;

              default:
                include = true;
                break;
            }
          }

          if (!include) continue;

          int type = 1;
          int health = baseHealth + r;

          double chance = random.nextDouble();
          if (chance < 0.12 && tier >= 2) {
            type = 2; // Armored
            health = (baseHealth * 1.4).round();
          } else if (chance < 0.22 && tier >= 3) {
            type = 3; // Heavy
            health = baseHealth * 2;
          } else if (chance < 0.30 && tier >= 2) {
            type = 4; // Explosive
            health = baseHealth;
          } else if (chance < 0.38 && tier >= 4) {
            type = 5; // Moving
            health = baseHealth + 2;
          } else if (chance < 0.45) {
            type = 6; // Bonus
            health = max(1, baseHealth ~/ 2);
          }

          bricks.add(BrickConfig(
            row: r,
            col: c,
            type: type,
            health: max(1, health),
          ));
        }
      }

      int star3Score = bricks.length * baseHealth * 15;
      int star2Score = bricks.length * baseHealth * 8;

      levels.add(LevelModel(
        levelNumber: i,
        difficultyTier: tier,
        bricks: bricks,
        star3Score: star3Score,
        star2Score: star2Score,
      ));
    }

    return levels;
  }
}
