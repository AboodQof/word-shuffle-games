import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:confetti/confetti.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../data/models/game_state_model.dart';
import '../../controllers/daily_challenge_controller.dart';
import '../widgets/letter_tile_widget.dart';
import '../widgets/word_slot.dart';
import '../widgets/coin_display.dart';
import '../../controllers/game_controller.dart';

class DailyChallengeScreen extends StatefulWidget {
  const DailyChallengeScreen({super.key});

  @override
  State<DailyChallengeScreen> createState() => _DailyChallengeScreenState();
}

class _DailyChallengeScreenState extends State<DailyChallengeScreen> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 4),
    );
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dailyCtrl = Get.find<DailyChallengeController>();
    final gameCtrl = Get.find<GameController>();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              emissionFrequency: 0.06,
              numberOfParticles: 20,
              colors: const [
                AppColors.accent,
                AppColors.accentLight,
                AppColors.primaryLight,
                AppColors.success,
              ],
            ),

            SafeArea(
              child: Obx(() {
                final status = dailyCtrl.gameStatus;
                final isCompleted = dailyCtrl.isCompleted;

                if (status == GameStatus.victory || isCompleted) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    _confettiController.play();
                  });
                  return _CompletedView(
                    word: dailyCtrl.todayWord,
                    onBack: () => Get.back(),
                  );
                }

                if (status == GameStatus.idle) {
                  return _IntroView(
                    hint: dailyCtrl.todayHint,
                    wordLength: dailyCtrl.todayWord.length,
                    onStart: () => dailyCtrl.startDailyChallenge(),
                    onBack: () => Get.back(),
                  );
                }

                // Playing
                return _PlayingView(
                  dailyCtrl: dailyCtrl,
                  gameCtrl: gameCtrl,
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _IntroView extends StatelessWidget {
  final String hint;
  final int wordLength;
  final VoidCallback onStart;
  final VoidCallback onBack;

  const _IntroView({
    required this.hint,
    required this.wordLength,
    required this.onStart,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dateStr =
        '${now.day} ${_monthName(now.month)} ${now.year}';

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.textPrimary),
                onPressed: onBack,
              ),
            ],
          ),
        ),
        const Spacer(),
        const Text('📅', style: TextStyle(fontSize: 72))
            .animate()
            .scale(
              begin: const Offset(0.5, 0.5),
              duration: const Duration(milliseconds: 600),
              curve: Curves.elasticOut,
            ),
        const SizedBox(height: 16),
        Text('DAILY CHALLENGE', style: AppTextStyles.displaySmall.copyWith(color: AppColors.accent)),
        const SizedBox(height: 4),
        Text(dateStr, style: AppTextStyles.bodyMedium),
        const SizedBox(height: 32),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.backgroundCard,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
            ),
            child: Column(
              children: [
                Text('Today\'s Clue', style: AppTextStyles.headlineSmall.copyWith(color: AppColors.accent)),
                const SizedBox(height: 10),
                Text(hint, style: AppTextStyles.bodyMedium, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                Text('$wordLength letters  •  🪙 50 bonus coins',
                    style: AppTextStyles.bodySmall),
              ],
            ),
          ),
        ),
        const SizedBox(height: 32),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: GestureDetector(
            onTap: onStart,
            child: Container(
              height: 56,
              decoration: BoxDecoration(
                gradient: AppColors.accentGradient,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accent.withValues(alpha: 0.4),
                    blurRadius: 15,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  '▶  START CHALLENGE',
                  style: AppTextStyles.buttonLarge.copyWith(color: const Color(0xFF1A1035)),
                ),
              ),
            ),
          ),
        ),
        const Spacer(),
      ],
    );
  }

  String _monthName(int month) {
    const months = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month];
  }
}

class _PlayingView extends StatelessWidget {
  final DailyChallengeController dailyCtrl;
  final GameController gameCtrl;

  const _PlayingView({required this.dailyCtrl, required this.gameCtrl});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.close, color: AppColors.textPrimary),
                onPressed: () => Get.back(),
              ),
              const Spacer(),
              Text('📅 Daily Challenge', style: AppTextStyles.headlineMedium),
              const Spacer(),
              Obx(() => CoinDisplay(coins: gameCtrl.coins, isCompact: true)),
            ],
          ),
        ),

        // Hint
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.backgroundCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
            ),
            child: Column(
              children: [
                Text('💡  ${dailyCtrl.todayHint}',
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontStyle: FontStyle.italic,
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center),
                const SizedBox(height: 4),
                Text('${dailyCtrl.todayWord.length} letters  •  🪙 50 bonus',
                    style: AppTextStyles.bodySmall),
              ],
            ),
          ),
        ),

        const Spacer(),

        // Answer slots
        Obx(() {
          final slots = dailyCtrl.answerSlots;
          final isWrong = dailyCtrl.isWrongAnswer;
          final tileSize = _calcTileSize(context, dailyCtrl.todayWord.length);

          return Wrap(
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
                  onTap: () => dailyCtrl.tapSlot(i),
                ).animate(target: isWrong ? 1 : 0).shakeX(
                      amount: 6,
                      duration: const Duration(milliseconds: 400),
                    ),
              ),
            ),
          );
        }),

        const Spacer(),

        // Wrong label
        Obx(() => AnimatedOpacity(
              opacity: dailyCtrl.isWrongAnswer ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 200),
              child: Text(
                '❌  Wrong! Try again',
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.error),
              ),
            )),

        const SizedBox(height: 8),

        // Scrambled tiles
        Obx(() {
          final tiles = dailyCtrl.scrambledTiles;
          final tileSize = _calcTileSize(context, dailyCtrl.todayWord.length);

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
                    onTap: () => dailyCtrl.tapTile(i),
                  ),
                );
              },
            ),
          );
        }),

        const Spacer(),

        // No hints in daily challenge
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            '🚫 No hints available in Daily Challenge',
            style: AppTextStyles.bodySmall,
            textAlign: TextAlign.center,
          ),
        ),

        const SizedBox(height: 20),
      ],
    );
  }

  double _calcTileSize(BuildContext context, int wordLength) {
    final screenWidth = MediaQuery.of(context).size.width;
    final available = screenWidth - 40;
    final spacing = (wordLength - 1) * 10;
    final size = (available - spacing) / wordLength;
    return size.clamp(40.0, 64.0);
  }
}

class _CompletedView extends StatelessWidget {
  final String word;
  final VoidCallback onBack;

  const _CompletedView({required this.word, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🎉', style: TextStyle(fontSize: 72))
                .animate()
                .scale(
                  begin: const Offset(0.0, 0.0),
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.elasticOut,
                ),
            const SizedBox(height: 20),
            Text(
              'CHALLENGE COMPLETE!',
              style: AppTextStyles.displaySmall.copyWith(color: AppColors.accent),
              textAlign: TextAlign.center,
            ).animate().fadeIn(delay: const Duration(milliseconds: 300)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                word,
                style: AppTextStyles.displaySmall.copyWith(letterSpacing: 6),
              ),
            ).animate().scale(
                  begin: const Offset(0.8, 0.8),
                  delay: const Duration(milliseconds: 200),
                  curve: Curves.elasticOut,
                ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.backgroundCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.accent.withValues(alpha: 0.4)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('🪙', style: TextStyle(fontSize: 28)),
                  const SizedBox(width: 8),
                  Text('+50 Bonus Coins Earned!',
                      style: AppTextStyles.headlineSmall.copyWith(
                        color: AppColors.accent,
                      )),
                ],
              ),
            ).animate().fadeIn(delay: const Duration(milliseconds: 500)),
            const SizedBox(height: 12),
            Text(
              'Come back tomorrow for a new word!',
              style: AppTextStyles.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            GestureDetector(
              onTap: onBack,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text('Back to Home', style: AppTextStyles.button),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
