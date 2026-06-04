import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../data/models/level_model.dart';
import '../../controllers/game_controller.dart';
import '../widgets/coin_display.dart';
import '../widgets/hint_bar.dart';
import '../widgets/letter_tile_widget.dart';
import '../widgets/word_slot.dart';

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  Color _diffColor(Difficulty d) {
    switch (d) {
      case Difficulty.easy:
        return AppColors.easy;
      case Difficulty.medium:
        return AppColors.medium;
      case Difficulty.hard:
        return AppColors.hard;
    }
  }

  String _diffLabel(Difficulty d) {
    switch (d) {
      case Difficulty.easy:
        return 'EASY';
      case Difficulty.medium:
        return 'MEDIUM';
      case Difficulty.hard:
        return 'HARD';
    }
  }

  @override
  Widget build(BuildContext context) {
    final gameCtrl = Get.find<GameController>();

    return Obx(() {
      final level = gameCtrl.currentLevel;
      final isWrong = gameCtrl.isWrongAnswer;

      return Scaffold(
        body: Container(
          decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
          child: SafeArea(
            child: Column(
              children: [
                // â”€â”€ Header â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.textPrimary),
                        onPressed: () => Get.back(),
                      ),
                      const Spacer(),
                      // Level + Difficulty chip
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            'Level ${level.id}',
                            style: AppTextStyles.headlineMedium,
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: _diffColor(level.difficulty).withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: _diffColor(level.difficulty).withValues(alpha: 0.6),
                              ),
                            ),
                            child: Text(
                              _diffLabel(level.difficulty),
                              style: AppTextStyles.bodySmall.copyWith(
                                color: _diffColor(level.difficulty),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Obx(() => CoinDisplay(coins: gameCtrl.coins, isCompact: true)),
                    ],
                  ),
                ),

                // â”€â”€ Category + Hint â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    decoration: BoxDecoration(
                      color: AppColors.backgroundCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.primaryLight.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('🏷️', style: TextStyle(fontSize: 16)),
                            const SizedBox(width: 6),
                            Text(
                              level.category,
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.accent,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          level.hint,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.textSecondary,
                            fontStyle: FontStyle.italic,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${level.wordLength} letters  •  🪙 ${level.coinsReward}',
                          style: AppTextStyles.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),

                const Spacer(),

                // â”€â”€ Answer Slots â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Obx(() {
                    final slots = gameCtrl.answerSlots;
                    final tileSize = _calcTileSize(context, level.wordLength);

                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: List.generate(
                          slots.length,
                          (i) => SizedBox(
                            width: tileSize,
                            height: tileSize,
                            child: WordSlot(
                              letter: slots[i],
                              isWrong: isWrong && slots[i] != null,
                              onTap: () => gameCtrl.tapAnswerSlot(i),
                            )
                                .animate(target: isWrong ? 1 : 0)
                                .shakeX(
                                  amount: 6,
                                  duration: const Duration(milliseconds: 400),
                                ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),

                const Spacer(),

                // â”€â”€ Wrong answer label â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
                AnimatedOpacity(
                  opacity: isWrong ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 200),
                  child: Text(
                    '❌  Wrong! Try again',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.error,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // â”€â”€ Scrambled Tiles â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Obx(() {
                    final tiles = gameCtrl.scrambledTiles;
                    final tileSize = _calcTileSize(context, level.wordLength);
                    final isSmall = tileSize < 52;

                    return Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 10,
                      runSpacing: 10,
                      children: List.generate(
                        tiles.length,
                        (i) {
                          final tile = tiles[i];
                          if (tile.letter.isEmpty) return const SizedBox.shrink();
                          return SizedBox(
                            width: tileSize,
                            height: tileSize,
                            child: LetterTileWidget(
                              tile: tile,
                              isSmall: isSmall,
                              onTap: () => gameCtrl.tapScrambledTile(i),
                            ),
                          );
                        },
                      ),
                    );
                  }),
                ),

                const Spacer(),

                // â”€â”€ Hint Bar â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Obx(
                    () => HintBar(
                      coins: gameCtrl.coins,
                      onRevealLetter: () {
                        final success = gameCtrl.revealLetter();
                        if (!success) {
                          _showNotEnoughCoins(context);
                        }
                      },
                      onRemoveWrong: () {
                        final success = gameCtrl.removeWrongLetters();
                        if (!success) {
                          _showNotEnoughCoins(context);
                        }
                      },
                      onSkipLevel: () => _confirmSkip(context, gameCtrl),
                    ),
                  ),
                ),

                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      );
    });
  }

  double _calcTileSize(BuildContext context, int wordLength) {
    final screenWidth = MediaQuery.of(context).size.width;
    final available = screenWidth - 40; // 20px padding each side
    final spacing = (wordLength - 1) * 10;
    final size = (available - spacing) / wordLength;
    return size.clamp(40.0, 64.0);
  }

  void _showNotEnoughCoins(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Not enough coins! Complete more levels to earn coins.'),
        backgroundColor: AppColors.backgroundCard,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _confirmSkip(BuildContext context, GameController gameCtrl) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Skip Level?', style: AppTextStyles.headlineMedium),
        content: Text(
          'Skipping costs 🪙 20 coins and earns no reward.',
          style: AppTextStyles.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: AppTextStyles.button.copyWith(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await gameCtrl.skipLevel();
              if (success) Get.toNamed('/victory');
            },
            child: const Text('Skip'),
          ),
        ],
      ),
    );
  }
}
