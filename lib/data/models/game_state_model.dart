/// Represents the state of a single letter tile on the board
class LetterTile {
  final String letter;
  final int originalIndex; // index in the scrambled list
  bool isPlaced;
  bool isRevealed; // revealed by hint

  LetterTile({
    required this.letter,
    required this.originalIndex,
    this.isPlaced = false,
    this.isRevealed = false,
  });
}

enum GameStatus {
  idle,
  playing,
  validating,
  victory,
  wrongAnswer,
}

class GameStateModel {
  final List<LetterTile> scrambledTiles;
  final List<String?> answerSlots; // null = empty slot
  final GameStatus status;
  final int currentLevelId;
  final int hintsUsed;

  const GameStateModel({
    required this.scrambledTiles,
    required this.answerSlots,
    required this.status,
    required this.currentLevelId,
    required this.hintsUsed,
  });

  GameStateModel copyWith({
    List<LetterTile>? scrambledTiles,
    List<String?>? answerSlots,
    GameStatus? status,
    int? currentLevelId,
    int? hintsUsed,
  }) {
    return GameStateModel(
      scrambledTiles: scrambledTiles ?? this.scrambledTiles,
      answerSlots: answerSlots ?? this.answerSlots,
      status: status ?? this.status,
      currentLevelId: currentLevelId ?? this.currentLevelId,
      hintsUsed: hintsUsed ?? this.hintsUsed,
    );
  }

  bool get isComplete =>
      !answerSlots.any((s) => s == null) &&
      status == GameStatus.playing;

  String get currentAnswer =>
      answerSlots.map((s) => s ?? '').join();
}
