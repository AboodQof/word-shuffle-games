import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';

class GameRepository {
  final SharedPreferences _prefs;

  GameRepository(this._prefs);

  // â”€â”€ Coins â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  int getCoins() => _prefs.getInt(AppConstants.keyCoins) ?? AppConstants.startingCoins;

  Future<void> saveCoins(int coins) =>
      _prefs.setInt(AppConstants.keyCoins, coins);

  int getTotalCoinsEarned() =>
      _prefs.getInt(AppConstants.keyTotalCoinsEarned) ?? 0;

  Future<void> saveTotalCoinsEarned(int total) =>
      _prefs.setInt(AppConstants.keyTotalCoinsEarned, total);

  // â”€â”€ Completed Levels â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Set<int> getCompletedLevels() {
    final raw = _prefs.getString(AppConstants.keyCompletedLevels);
    if (raw == null) return {};
    final List<dynamic> list = jsonDecode(raw);
    return list.map((e) => e as int).toSet();
  }

  Future<void> saveCompletedLevels(Set<int> levels) =>
      _prefs.setString(AppConstants.keyCompletedLevels, jsonEncode(levels.toList()));

  Future<void> markLevelComplete(int levelId) async {
    final levels = getCompletedLevels();
    levels.add(levelId);
    await saveCompletedLevels(levels);
  }

  // â”€â”€ Streak â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  int getCurrentStreak() =>
      _prefs.getInt(AppConstants.keyCurrentStreak) ?? 0;

  Future<void> saveCurrentStreak(int streak) =>
      _prefs.setInt(AppConstants.keyCurrentStreak, streak);

  String? getLastPlayedDate() =>
      _prefs.getString(AppConstants.keyLastPlayedDate);

  Future<void> saveLastPlayedDate(String date) =>
      _prefs.setString(AppConstants.keyLastPlayedDate, date);

  // â”€â”€ Daily Challenge â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  List<String> getDailyCompletedDates() {
    final raw = _prefs.getString(AppConstants.keyDailyCompletedDates);
    if (raw == null) return [];
    final List<dynamic> list = jsonDecode(raw);
    return list.map((e) => e as String).toList();
  }

  Future<void> saveDailyCompletedDates(List<String> dates) =>
      _prefs.setString(AppConstants.keyDailyCompletedDates, jsonEncode(dates));

  bool isDailyCompletedForDate(String date) =>
      getDailyCompletedDates().contains(date);

  Future<void> markDailyCompleted(String date) async {
    final dates = getDailyCompletedDates();
    if (!dates.contains(date)) {
      dates.add(date);
      await saveDailyCompletedDates(dates);
    }
  }

  // â”€â”€ Settings â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  bool getSoundEnabled() =>
      _prefs.getBool(AppConstants.keySoundEnabled) ?? true;

  Future<void> saveSoundEnabled(bool value) =>
      _prefs.setBool(AppConstants.keySoundEnabled, value);

  bool getMusicEnabled() =>
      _prefs.getBool(AppConstants.keyMusicEnabled) ?? true;

  Future<void> saveMusicEnabled(bool value) =>
      _prefs.setBool(AppConstants.keyMusicEnabled, value);

  // â”€â”€ Hints â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Map<int, int> getHintLevelsUsed() {
    final raw = _prefs.getString(AppConstants.keyHintLevelsUsed);
    if (raw == null) return {};
    final Map<String, dynamic> map = jsonDecode(raw);
    return map.map((k, v) => MapEntry(int.parse(k), v as int));
  }

  Future<void> saveHintLevelsUsed(Map<int, int> hints) {
    final map = hints.map((k, v) => MapEntry(k.toString(), v));
    return _prefs.setString(AppConstants.keyHintLevelsUsed, jsonEncode(map));
  }

  // â”€â”€ Reset â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Future<void> resetAllProgress() async {
    await _prefs.remove(AppConstants.keyCompletedLevels);
    await _prefs.remove(AppConstants.keyCoins);
    await _prefs.remove(AppConstants.keyCurrentStreak);
    await _prefs.remove(AppConstants.keyLastPlayedDate);
    await _prefs.remove(AppConstants.keyDailyCompletedDates);
    await _prefs.remove(AppConstants.keyHintLevelsUsed);
    await _prefs.remove(AppConstants.keyTotalCoinsEarned);
  }
}
