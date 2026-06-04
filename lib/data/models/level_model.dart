enum Difficulty { easy, medium, hard }

class LevelModel {
  final int id;
  final String word;
  final String hint;
  final String category;
  final Difficulty difficulty;
  final int coinsReward;

  const LevelModel({
    required this.id,
    required this.word,
    required this.hint,
    required this.category,
    required this.difficulty,
    required this.coinsReward,
  });

  int get wordLength => word.length;
}
