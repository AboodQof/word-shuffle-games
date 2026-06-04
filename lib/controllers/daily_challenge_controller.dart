import 'package:get/get.dart';
import '../../core/constants/app_constants.dart';
import '../../data/levels/word_levels.dart';
import '../../data/models/game_state_model.dart';
import '../../data/repositories/game_repository.dart';
import 'game_controller.dart';

class DailyChallengeController extends GetxController {
  final GameRepository _repository;

  DailyChallengeController(this._repository);

  final _isCompleted = false.obs;
  final _gameStatus = GameStatus.idle.obs;
  final _scrambledTiles = <LetterTile>[].obs;
  final _answerSlots = <String?>[].obs;
  final _isWrongAnswer = false.obs;

  bool get isCompleted => _isCompleted.value;
  GameStatus get gameStatus => _gameStatus.value;
  List<LetterTile> get scrambledTiles => _scrambledTiles;
  List<String?> get answerSlots => _answerSlots;
  bool get isWrongAnswer => _isWrongAnswer.value;

  String get todayString {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  String get todayWord {
    final now = DateTime.now();
    final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays;
    final index = dayOfYear % WordLevels.dailyChallengeWords.length;
    return WordLevels.dailyChallengeWords[index];
  }

  String get todayHint {
    final now = DateTime.now();
    final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays;
    final index = dayOfYear % WordLevels.dailyChallengeHints.length;
    return WordLevels.dailyChallengeHints[index];
  }

  @override
  void onInit() {
    super.onInit();
    _isCompleted.value = _repository.isDailyCompletedForDate(todayString);
  }

  void startDailyChallenge() {
    _isWrongAnswer.value = false;
    _gameStatus.value = GameStatus.playing;
    _setupScrambled();
  }

  void _setupScrambled() {
    final word = todayWord;
    final letters = word.split('');
    final shuffled = List<String>.from(letters);
    int attempts = 0;
    do {
      shuffled.shuffle();
      attempts++;
    } while (shuffled.join() == word && attempts < 20);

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

  void tapTile(int tileIndex) {
    if (_gameStatus.value != GameStatus.playing) return;
    final tile = _scrambledTiles[tileIndex];
    if (tile.isPlaced) return;

    final slotIndex = _answerSlots.indexWhere((s) => s == null);
    if (slotIndex == -1) return;

    final updatedTiles = List<LetterTile>.from(_scrambledTiles);
    updatedTiles[tileIndex] = LetterTile(
      letter: tile.letter,
      originalIndex: tile.originalIndex,
      isPlaced: true,
    );
    _scrambledTiles.value = updatedTiles;

    final updatedSlots = List<String?>.from(_answerSlots);
    updatedSlots[slotIndex] = tile.letter;
    _answerSlots.value = updatedSlots;

    if (!updatedSlots.contains(null)) _validate();
  }

  void tapSlot(int slotIndex) {
    if (_gameStatus.value != GameStatus.playing) return;
    final letter = _answerSlots[slotIndex];
    if (letter == null) return;

    final tileIndex = _scrambledTiles.indexWhere(
      (t) => t.isPlaced && !t.isRevealed && t.letter == letter,
    );
    if (tileIndex == -1) return;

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

  Future<void> _validate() async {
    final answer = _answerSlots.map((s) => s ?? '').join();
    if (answer == todayWord) {
      _gameStatus.value = GameStatus.victory;
      _isCompleted.value = true;

      // Award bonus coins
      final gameCtrl = Get.find<GameController>();
      gameCtrl.addCoins(AppConstants.dailyChallengeBonusCoins);
      await _repository.saveCoins(gameCtrl.coins);
      await _repository.markDailyCompleted(todayString);
    } else {
      _isWrongAnswer.value = true;
      Future.delayed(const Duration(milliseconds: 800), () {
        _isWrongAnswer.value = false;
      });
    }
  }

  void reset() {
    _gameStatus.value = GameStatus.idle;
    _scrambledTiles.value = [];
    _answerSlots.value = [];
  }
}
