import 'package:get/get.dart';
import 'dart:math' as math;
import '../../core/constants/app_constants.dart';
import '../../data/models/game_state_model.dart';
import '../../data/models/level_model.dart';
import '../../data/levels/word_levels.dart';
import '../../data/repositories/game_repository.dart';

class GameController extends GetxController {
  final GameRepository _repository;

  GameController(this._repository);

  // أ¢â€‌â‚¬أ¢â€‌â‚¬ Observables (exposed for reset) أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬
  final _coins = 0.obs;
  final _completedLevels = <int>{}.obs;
  final _currentStreak = 0.obs;
  final _currentLevelIndex = 0.obs;
  final _gameStatus = GameStatus.idle.obs;
  final _scrambledTiles = <LetterTile>[].obs;
  final _answerSlots = <String?>[].obs;
  final _hintsUsedThisLevel = 0.obs;
  final _isWrongAnswer = false.obs;
  final _lastCoinsEarned = 0.obs;
  final _streakBonus = 0.obs;

  // Expose repository for reset (used by SettingsController)
  GameRepository get repository => _repository;

  // أ¢â€‌â‚¬أ¢â€‌â‚¬ Getters أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬
  int get coins => _coins.value;
  Set<int> get completedLevels => _completedLevels;
  int get currentStreak => _currentStreak.value;
  int get currentLevelIndex => _currentLevelIndex.value;
  GameStatus get gameStatus => _gameStatus.value;
  List<LetterTile> get scrambledTiles => _scrambledTiles;
  List<String?> get answerSlots => _answerSlots;
  int get hintsUsedThisLevel => _hintsUsedThisLevel.value;
  bool get isWrongAnswer => _isWrongAnswer.value;
  int get lastCoinsEarned => _lastCoinsEarned.value;
  int get streakBonus => _streakBonus.value;

  LevelModel get currentLevel => WordLevels.levels[_currentLevelIndex.value];
  List<LevelModel> get allLevels => WordLevels.levels;

  bool isLevelUnlocked(int index) {
    if (index == 0) return true;
    return _completedLevels.contains(index); // level id of previous = index (1-based id)
  }

  bool isLevelCompleted(int levelId) => _completedLevels.contains(levelId);

  int get nextUnlockedLevel {
    for (int i = 0; i < WordLevels.levels.length; i++) {
      if (!_completedLevels.contains(WordLevels.levels[i].id)) return i;
    }
    return WordLevels.levels.length - 1;
  }

  // أ¢â€‌â‚¬أ¢â€‌â‚¬ Initialization أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬
  @override
  void onInit() {
    super.onInit();
    _loadProgress();
  }

  void _loadProgress() {
    _coins.value = _repository.getCoins();
    _completedLevels.assignAll(_repository.getCompletedLevels());
    _currentStreak.value = _repository.getCurrentStreak();
    _updateStreak();
  }

  void _updateStreak() {
    final lastPlayed = _repository.getLastPlayedDate();

    if (lastPlayed == null) return;

    final lastDate = DateTime.tryParse(lastPlayed);
    if (lastDate == null) return;

    final todayDate = DateTime.now();
    final diff = todayDate.difference(lastDate).inDays;

    if (diff == 0) {
      // Same day, streak unchanged
    } else if (diff == 1) {
      // Consecutive day, will increment when a level completes
    } else {
      // Streak broken
      _currentStreak.value = 0;
      _repository.saveCurrentStreak(0);
    }

  }

  // أ¢â€‌â‚¬أ¢â€‌â‚¬ Game flow أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬
  void startLevel(int levelIndex) {
    _currentLevelIndex.value = levelIndex;
    _hintsUsedThisLevel.value = 0;
    _isWrongAnswer.value = false;
    _gameStatus.value = GameStatus.playing;
    _setupScrambled();
  }

  void _setupScrambled() {
    final word = currentLevel.word;
    final letters = word.split('');

    // Add extra random letters to make it challenging and make Remove button useful
    final random = math.Random();
    const alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    for (int i = 0; i < 4; i++) {
      letters.add(alphabet[random.nextInt(alphabet.length)]);
    }

    final shuffled = _shuffleLetters(letters, word);

    _scrambledTiles.value = List.generate(
      shuffled.length,
      (i) => LetterTile(
        letter: shuffled[i],
        originalIndex: i,
        isPlaced: false,
      ),
    );

    _answerSlots.value = List.filled(word.length, null);
  }

  List<String> _shuffleLetters(List<String> letters, String originalWord) {
    final shuffled = List<String>.from(letters);

    // Keep shuffling until result starts with something different from original word
    int attempts = 0;
    do {
      shuffled.shuffle();
      attempts++;
    } while (shuffled.take(originalWord.length).join() == originalWord && attempts < 20);

    return shuffled;
  }

  // ─── Tap tile ───────────────────────────────────────────────────────
  void tapScrambledTile(int tileIndex) {
    if (_gameStatus.value != GameStatus.playing) return;

    final tile = _scrambledTiles[tileIndex];
    if (tile.isPlaced) return;

    // Find first empty slot
    final slotIndex = _answerSlots.indexWhere((s) => s == null);
    if (slotIndex == -1) return;

    final updatedTiles = List<LetterTile>.from(_scrambledTiles);
    updatedTiles[tileIndex] = LetterTile(
      letter: tile.letter,
      originalIndex: tile.originalIndex,
      isPlaced: true,
      isRevealed: tile.isRevealed,
    );
    _scrambledTiles.value = updatedTiles;

    final updatedSlots = List<String?>.from(_answerSlots);
    updatedSlots[slotIndex] = tile.letter;
    _answerSlots.value = updatedSlots;

    _isWrongAnswer.value = false;

    if (!updatedSlots.contains(null)) {
      _validateAnswer();
    }
  }

  // أ¢â€‌â‚¬أ¢â€‌â‚¬ Tap slot (return tile) أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬
  void tapAnswerSlot(int slotIndex) {
    if (_gameStatus.value != GameStatus.playing) return;
    final letter = _answerSlots[slotIndex];
    if (letter == null) return;

    // Find the matching placed tile (not revealed)
    final tileIndex = _scrambledTiles.indexWhere(
      (t) => t.isPlaced && !t.isRevealed && t.letter == letter,
    );

    // Also check revealed tiles but don't allow returning them
    if (tileIndex == -1) return; // revealed tile, can't return

    // Check if the placed tile at this slot is revealed
    // We need to track which tile occupies which slot; simpler: block if revealed
    final updatedSlots = List<String?>.from(_answerSlots);
    updatedSlots[slotIndex] = null;
    _answerSlots.value = updatedSlots;

    final updatedTiles = List<LetterTile>.from(_scrambledTiles);
    updatedTiles[tileIndex] = LetterTile(
      letter: updatedTiles[tileIndex].letter,
      originalIndex: updatedTiles[tileIndex].originalIndex,
      isPlaced: false,
    );
    _scrambledTiles.value = updatedTiles;

    _isWrongAnswer.value = false;
  }

  // أ¢â€‌â‚¬أ¢â€‌â‚¬ Validate أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬
  void _validateAnswer() {
    final answer = _answerSlots.map((s) => s ?? '').join();
    final correct = currentLevel.word;

    if (answer == correct) {
      _onVictory().then((_) {
        // Automatically go to Victory screen after a short delay
        Future.delayed(const Duration(milliseconds: 500), () {
          Get.toNamed('/victory');
        });
      });
    } else {
      _isWrongAnswer.value = true;
      Future.delayed(const Duration(milliseconds: 800), () {
        _isWrongAnswer.value = false;
      });
    }
  }

  Future<void> _onVictory() async {
    _gameStatus.value = GameStatus.victory;

    // Calculate coins
    final baseReward = currentLevel.coinsReward;
    final hintPenalty = _hintsUsedThisLevel.value * 3;
    final earned = (baseReward - hintPenalty).clamp(5, baseReward);
    _lastCoinsEarned.value = earned;

    // Streak bonus
    _streakBonus.value = 0;
    final today = _todayString();
    final lastPlayed = _repository.getLastPlayedDate();
    if (lastPlayed != today) {
      final lastDate = DateTime.tryParse(lastPlayed ?? '');
      final todayDate = DateTime.now();
      if (lastDate != null &&
          todayDate.difference(lastDate).inDays == 1) {
        _currentStreak.value++;
      } else if (lastDate == null) {
        _currentStreak.value = 1;
      } else if (todayDate.difference(lastDate).inDays > 1) {
        _currentStreak.value = 1;
      }
      await _repository.saveCurrentStreak(_currentStreak.value);
      await _repository.saveLastPlayedDate(today);
    }

    if (_currentStreak.value >= 7) {
      _streakBonus.value = AppConstants.streakBonus7Days;
    } else if (_currentStreak.value >= 3) {
      _streakBonus.value = AppConstants.streakBonus3Days;
    }

    final totalEarned = earned + _streakBonus.value;
    _coins.value += totalEarned;

    // Save
    await _repository.saveCoins(_coins.value);
    await _repository.markLevelComplete(currentLevel.id);
    _completedLevels.assignAll(_repository.getCompletedLevels());
  }

  // أ¢â€‌â‚¬أ¢â€‌â‚¬ Hints أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬
  bool revealLetter() {
    if (_coins.value < AppConstants.hintRevealLetterCost) return false;
    if (_gameStatus.value != GameStatus.playing) return false;

    final word = currentLevel.word;
    final slots = List<String?>.from(_answerSlots);

    // Find first wrong or empty slot
    int targetSlot = -1;
    for (int i = 0; i < slots.length; i++) {
      if (slots[i] != word[i]) {
        targetSlot = i;
        break;
      }
    }
    if (targetSlot == -1) return false;

    final correctLetter = word[targetSlot];

    // If slot has wrong letter, return it
    if (slots[targetSlot] != null) {
      final wrongLetter = slots[targetSlot]!;
      final tileIdx = _scrambledTiles.indexWhere(
        (t) => t.isPlaced && t.letter == wrongLetter && !t.isRevealed,
      );
      if (tileIdx != -1) {
        final updatedTiles = List<LetterTile>.from(_scrambledTiles);
        updatedTiles[tileIdx] = LetterTile(
          letter: updatedTiles[tileIdx].letter,
          originalIndex: updatedTiles[tileIdx].originalIndex,
          isPlaced: false,
        );
        _scrambledTiles.value = updatedTiles;
      }
    }

    // Place the correct letter and mark as revealed
    slots[targetSlot] = correctLetter;
    _answerSlots.value = slots;

    // Mark the tile as placed + revealed
    final tileIdx = _scrambledTiles.indexWhere(
      (t) => !t.isPlaced && t.letter == correctLetter,
    );
    if (tileIdx != -1) {
      final updatedTiles = List<LetterTile>.from(_scrambledTiles);
      updatedTiles[tileIdx] = LetterTile(
        letter: updatedTiles[tileIdx].letter,
        originalIndex: updatedTiles[tileIdx].originalIndex,
        isPlaced: true,
        isRevealed: true,
      );
      _scrambledTiles.value = updatedTiles;
    }

    _coins.value -= AppConstants.hintRevealLetterCost;
    _hintsUsedThisLevel.value++;
    _repository.saveCoins(_coins.value);

    if (!_answerSlots.contains(null) &&
        _answerSlots.every((s) => s != null)) {
      _validateAnswer();
    }

    return true;
  }

  bool removeWrongLetters() {
    if (_coins.value < AppConstants.hintRemoveWrongCost) return false;
    if (_gameStatus.value != GameStatus.playing) return false;

    final word = currentLevel.word;
    final wordLetters = word.split('');
    final updatedTiles = List<LetterTile>.from(_scrambledTiles);

    // Count needed letters
    final neededCounts = <String, int>{};
    for (var char in wordLetters) {
      neededCounts[char] = (neededCounts[char] ?? 0) + 1;
    }

    // Subtract placed or revealed letters
    for (final tile in updatedTiles) {
      if ((tile.isPlaced || tile.isRevealed) && tile.letter.isNotEmpty) {
        if (neededCounts.containsKey(tile.letter)) {
          neededCounts[tile.letter] = neededCounts[tile.letter]! - 1;
        }
      }
    }

    bool removedAny = false;
    // Remove ONE letter that is not needed
    for (int i = 0; i < updatedTiles.length; i++) {
      final tile = updatedTiles[i];
      if (!tile.isPlaced && !tile.isRevealed && tile.letter.isNotEmpty) {
        final char = tile.letter;
        if ((neededCounts[char] ?? 0) > 0) {
          neededCounts[char] = neededCounts[char]! - 1;
        } else {
          // Extra letter found, remove it!
          updatedTiles[i] = LetterTile(
            letter: '',
            originalIndex: tile.originalIndex,
            isPlaced: true, // hide it
          );
          removedAny = true;
          break; // Remove only one per click
        }
      }
    }

    if (!removedAny) return false; // Nothing to remove

    _scrambledTiles.value = updatedTiles;

    _coins.value -= AppConstants.hintRemoveWrongCost;
    _hintsUsedThisLevel.value++;
    _repository.saveCoins(_coins.value);
    return true;
  }

  Future<bool> skipLevel() async {
    if (_coins.value < AppConstants.hintSkipLevelCost) return false;
    if (_gameStatus.value != GameStatus.playing) return false;

    _coins.value -= AppConstants.hintSkipLevelCost;
    _lastCoinsEarned.value = 0;
    _streakBonus.value = 0;
    _gameStatus.value = GameStatus.victory;

    await _repository.saveCoins(_coins.value);
    await _repository.markLevelComplete(currentLevel.id);
    _completedLevels.assignAll(_repository.getCompletedLevels());
    return true;
  }

  // أ¢â€‌â‚¬أ¢â€‌â‚¬ Navigation helpers أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬
  void goToNextLevel() {
    final nextIndex = _currentLevelIndex.value + 1;
    if (nextIndex < WordLevels.levels.length) {
      startLevel(nextIndex);
    }
  }

  void resetLevel() {
    _isWrongAnswer.value = false;
    _gameStatus.value = GameStatus.playing;
    _setupScrambled();
  }

  /// Public reset for settings screen
  Future<void> resetProgress() async {
    await _repository.resetAllProgress();
    _coins.value = 100;
    _completedLevels.clear();
    _currentStreak.value = 0;
  }

  // أ¢â€‌â‚¬أ¢â€‌â‚¬ Utility أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬
  String _todayString() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  void addCoins(int amount) {
    _coins.value += amount;
  }
}
