class AppConstants {
  // Storage keys
  static const String keyCompletedLevels = 'completed_levels';
  static const String keyCoins = 'coins';
  static const String keyCurrentStreak = 'current_streak';
  static const String keyLastPlayedDate = 'last_played_date';
  static const String keyDailyCompletedDates = 'daily_completed_dates';
  static const String keySoundEnabled = 'sound_enabled';
  static const String keyMusicEnabled = 'music_enabled';
  static const String keyHintLevelsUsed = 'hint_levels_used';
  static const String keyTotalCoinsEarned = 'total_coins_earned';

  // Hint costs
  static const int hintRevealLetterCost = 5;
  static const int hintRemoveWrongCost = 10;
  static const int hintSkipLevelCost = 20;

  // Rewards
  static const int dailyChallengeBonusCoins = 50;
  static const int streakBonus3Days = 15; // extra coins at 3-day streak
  static const int streakBonus7Days = 30; // extra coins at 7-day streak

  // Starting coins
  static const int startingCoins = 100;

  // Splash duration
  static const int splashDurationMs = 2500;

  // Animation durations
  static const int tileBounceMs = 200;
  static const int successAnimationMs = 1500;
  static const int pageTransitionMs = 350;

  // Grid
  static const int levelsPerRow = 5;

  // Max level
  static const int totalLevels = 110;
}
