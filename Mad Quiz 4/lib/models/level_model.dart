class LevelModel {
  final int levelNumber;
  final int difficultyTier; // 1: Beginner, 2: Easy, 3: Intermediate, 4: Advanced, 5: Expert, 6: Master
  final List<BrickConfig> bricks;
  final int star3Score;
  final int star2Score;

  LevelModel({
    required this.levelNumber,
    required this.difficultyTier,
    required this.bricks,
    required this.star3Score,
    required this.star2Score,
  });
}

class BrickConfig {
  final int row;
  final int col;
  final int type; // 1: Standard, 2: Armored, 3: Heavy, 4: Explosive, 5: Moving, 6: Bonus, 7: Multi
  final int health;

  BrickConfig({
    required this.row,
    required this.col,
    required this.type,
    required this.health,
  });
}
