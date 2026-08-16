import 'package:shared_preferences/shared_preferences.dart';
import '../models/game_mode.dart';

class StorageService {
  static const String _prefixHighScore = 'high_score_';
  static const String _keyDarkMode = 'is_dark_mode';
  static const String _keySoundEnabled = 'is_sound_enabled';

  final SharedPreferences _prefs;

  StorageService(this._prefs);

  static Future<StorageService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  // High Scores
  int getHighScore(GameType type) {
    return _prefs.getInt('$_prefixHighScore${type.name}') ?? 0;
  }

  Future<bool> saveHighScore(GameType type, int score) async {
    final currentHigh = getHighScore(type);
    if (score > currentHigh) {
      return await _prefs.setInt('$_prefixHighScore${type.name}', score);
    }
    return false;
  }

  Future<void> resetAllHighScores() async {
    for (var type in GameType.values) {
      await _prefs.remove('$_prefixHighScore${type.name}');
    }
  }

  // Theme Settings
  bool isDarkMode() {
    return _prefs.getBool(_keyDarkMode) ?? true; // Default to dark mode
  }

  Future<void> setDarkMode(bool isDark) async {
    await _prefs.setBool(_keyDarkMode, isDark);
  }

  // Sound Settings
  bool isSoundEnabled() {
    return _prefs.getBool(_keySoundEnabled) ?? true;
  }

  Future<void> setSoundEnabled(bool enabled) async {
    await _prefs.setBool(_keySoundEnabled, enabled);
  }
}