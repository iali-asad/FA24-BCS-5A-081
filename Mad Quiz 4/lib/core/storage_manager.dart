import 'package:shared_preferences/shared_preferences.dart';
import 'constants.dart';

class StorageManager {
  static late SharedPreferences _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static int getCoins() => _prefs.getInt(AppConstants.keyCoins) ?? 100;
  static Future<void> setCoins(int coins) async => await _prefs.setInt(AppConstants.keyCoins, coins);

  static int getHighScore() => _prefs.getInt(AppConstants.keyHighScore) ?? 0;
  static Future<void> setHighScore(int score) async {
    if (score > getHighScore()) {
      await _prefs.setInt(AppConstants.keyHighScore, score);
    }
  }

  static int getCurrentLevel() => _prefs.getInt(AppConstants.keyCurrentLevel) ?? 1;
  static Future<void> setCurrentLevel(int level) async => await _prefs.setInt(AppConstants.keyCurrentLevel, level);

  static int getUnlockedLevel() => _prefs.getInt(AppConstants.keyUnlockedLevel) ?? 1;
  static Future<void> setUnlockedLevel(int level) async {
    if (level > getUnlockedLevel()) {
      await _prefs.setInt(AppConstants.keyUnlockedLevel, level);
    }
  }

  static bool isSoundEnabled() => _prefs.getBool(AppConstants.keySoundEnabled) ?? true;
  static Future<void> setSoundEnabled(bool enabled) async => await _prefs.setBool(AppConstants.keySoundEnabled, enabled);

  static bool isMusicEnabled() => _prefs.getBool(AppConstants.keyMusicEnabled) ?? true;
  static Future<void> setMusicEnabled(bool enabled) async => await _prefs.setBool(AppConstants.keyMusicEnabled, enabled);

  static int getEndlessHighScore() => _prefs.getInt(AppConstants.keyEndlessHighScore) ?? 0;
  static Future<void> setEndlessHighScore(int score) async {
    if (score > getEndlessHighScore()) {
      await _prefs.setInt(AppConstants.keyEndlessHighScore, score);
    }
  }

  static int getDailyStreak() => _prefs.getInt(AppConstants.keyDailyRewardStreak) ?? 0;
  static Future<void> setDailyStreak(int streak) async => await _prefs.setInt(AppConstants.keyDailyRewardStreak, streak);

  static String getEquippedBall() => _prefs.getString('equipped_ball') ?? 'ball_cyan';
  static Future<void> setEquippedBall(String id) async => await _prefs.setString('equipped_ball', id);

  static String getEquippedPaddle() => _prefs.getString('equipped_paddle') ?? 'paddle_cyan';
  static Future<void> setEquippedPaddle(String id) async => await _prefs.setString('equipped_paddle', id);

  static List<String> getPurchasedItems() => _prefs.getStringList('purchased_items') ?? ['ball_cyan', 'paddle_cyan'];
  static Future<void> addPurchasedItem(String id) async {
    final list = getPurchasedItems();
    if (!list.contains(id)) {
      list.add(id);
      await _prefs.setStringList('purchased_items', list);
    }
  }
}
