class DailyRewardModel {
  final int day;
  final int coins;
  bool isClaimed;
  bool isToday;

  DailyRewardModel({
    required this.day,
    required this.coins,
    this.isClaimed = false,
    this.isToday = false,
  });
}
