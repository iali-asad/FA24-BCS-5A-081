class PlayerProfile {
  String name;
  int avatarId;
  int xp;
  int level;
  int gamesPlayed;
  int bricksDestroyed;
  int powerUpsCollected;

  PlayerProfile({
    required this.name,
    this.avatarId = 1,
    this.xp = 0,
    this.level = 1,
    this.gamesPlayed = 0,
    this.bricksDestroyed = 0,
    this.powerUpsCollected = 0,
  });
}
