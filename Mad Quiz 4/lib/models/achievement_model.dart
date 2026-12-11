class AchievementModel {
  final String id;
  final String title;
  final String description;
  final int rewardCoins;
  final int target;
  int progress;
  bool isCompleted;

  AchievementModel({
    required this.id,
    required this.title,
    required this.description,
    required this.rewardCoins,
    required this.target,
    this.progress = 0,
    this.isCompleted = false,
  });
}
