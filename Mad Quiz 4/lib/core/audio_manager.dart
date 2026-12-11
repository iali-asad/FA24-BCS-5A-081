import 'package:flutter/services.dart';
import 'package:flame_audio/flame_audio.dart';
import 'storage_manager.dart';

class AudioManager {
  static bool get _soundEnabled => StorageManager.isSoundEnabled();
  static bool get _musicEnabled => StorageManager.isMusicEnabled();

  static Future<void> init() async {
    try {
      await FlameAudio.audioCache.loadAll([]);
    } catch (_) {}
  }

  static void playTap() {
    if (!_soundEnabled) return;
    HapticFeedback.lightImpact();
    SystemSound.play(SystemSoundType.click);
  }

  static void playLaunch() {
    if (!_soundEnabled) return;
    HapticFeedback.mediumImpact();
    SystemSound.play(SystemSoundType.click);
  }

  static void playHit() {
    if (!_soundEnabled) return;
    HapticFeedback.lightImpact();
  }

  static void playDestroy() {
    if (!_soundEnabled) return;
    HapticFeedback.heavyImpact();
  }

  static void playVictory() {
    if (!_soundEnabled) return;
    HapticFeedback.vibrate();
  }

  static void playGameOver() {
    if (!_soundEnabled) return;
    HapticFeedback.vibrate();
  }

  static void playSound(String fileName) {
    if (!_soundEnabled) return;
    try {
      FlameAudio.play(fileName);
    } catch (_) {
      playTap();
    }
  }

  static void playBgm(String fileName) {
    if (!_musicEnabled) return;
    try {
      FlameAudio.bgm.play(fileName);
    } catch (_) {}
  }

  static void stopBgm() {
    try {
      FlameAudio.bgm.stop();
    } catch (_) {}
  }

  static void updateMusicState() {
    if (!StorageManager.isMusicEnabled()) {
      stopBgm();
    }
  }
}
