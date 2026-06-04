import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../data/models/level_model.dart';
import '../../controllers/game_controller.dart';
import '../widgets/coin_display.dart';

class LevelSelectScreen extends StatelessWidget {
  const LevelSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gameCtrl = Get.find<GameController>();
    final levels = gameCtrl.allLevels;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.textPrimary),
                      onPressed: () => Get.back(),
                    ),
                    Expanded(
                      child: Text(
                        'Choose Level',
                        style: AppTextStyles.headlineLarge,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Obx(() => CoinDisplay(coins: gameCtrl.coins, isCompact: true)),
                  ],
                ),
              ),

              // Difficulty legend
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _Legend(color: AppColors.easy, label: 'Easy'),
                    const SizedBox(width: 20),
                    _Legend(color: AppColors.medium, label: 'Medium'),
                    const SizedBox(width: 20),
                    _Legend(color: AppColors.hard, label: 'Hard'),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              // Progress
              Obx(() {
                final completed = gameCtrl.completedLevels.length;
                final total = levels.length;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: completed / total,
                            minHeight: 6,
                            backgroundColor: AppColors.backgroundCard,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                                AppColors.accent),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '$completed/$total',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.accent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                );
              }),

              const SizedBox(height: 12),

              // Grid
              Expanded(
                child: Obx(() {
                  // Explicitly read an observable to register it with GetX
                  // since itemBuilder runs lazily outside the Obx scope.
                  final _ = gameCtrl.completedLevels.length;
                  
                  return GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 5,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 1,
                    ),
                    itemCount: levels.length,
                    itemBuilder: (context, index) {
                      final level = levels[index];
                      final isCompleted = gameCtrl.isLevelCompleted(level.id);
                      final isUnlocked = index == 0 ||
                          gameCtrl.isLevelCompleted(levels[index - 1].id);

                      return _LevelBubble(
                        level: level,
                        index: index,
                        isCompleted: isCompleted,
                        isUnlocked: isUnlocked,
                        onTap: isUnlocked
                            ? () {
                                gameCtrl.startLevel(index);
                                Get.toNamed('/game');
                              }
                            : null,
                      )
                          .animate()
                          .scale(
                            begin: const Offset(0.5, 0.5),
                            end: const Offset(1.0, 1.0),
                            duration: const Duration(milliseconds: 400),
                            delay: Duration(milliseconds: (index % 15) * 30),
                            curve: Curves.elasticOut,
                          )
                          .fadeIn(
                            duration: const Duration(milliseconds: 300),
                            delay: Duration(milliseconds: (index % 15) * 30),
                          );
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;
  const _Legend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: AppTextStyles.bodySmall),
      ],
    );
  }
}

class _LevelBubble extends StatefulWidget {
  final LevelModel level;
  final int index;
  final bool isCompleted;
  final bool isUnlocked;
  final VoidCallback? onTap;

  const _LevelBubble({
    required this.level,
    required this.index,
    required this.isCompleted,
    required this.isUnlocked,
    this.onTap,
  });

  @override
  State<_LevelBubble> createState() => _LevelBubbleState();
}

class _LevelBubbleState extends State<_LevelBubble> {
  bool _isPressed = false;

  Color get _diffColor {
    switch (widget.level.difficulty) {
      case Difficulty.easy:
        return AppColors.easy;
      case Difficulty.medium:
        return AppColors.medium;
      case Difficulty.hard:
        return AppColors.hard;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => widget.isUnlocked
          ? setState(() => _isPressed = true)
          : null,
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap?.call();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.9 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          decoration: BoxDecoration(
            color: widget.isCompleted
                ? _diffColor.withValues(alpha: 0.2)
                : widget.isUnlocked
                    ? AppColors.backgroundCard
                    : AppColors.backgroundCard.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: widget.isCompleted
                  ? _diffColor
                  : widget.isUnlocked
                      ? _diffColor.withValues(alpha: 0.5)
                      : AppColors.textHint.withValues(alpha: 0.2),
              width: 2,
            ),
            boxShadow: widget.isUnlocked
                ? [
                    BoxShadow(
                      color: _diffColor.withValues(alpha: 0.2),
                      blurRadius: 8,
                      spreadRadius: 1,
                    ),
                  ]
                : [],
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.isCompleted)
                  Icon(Icons.check_circle, color: _diffColor, size: 18)
                else if (!widget.isUnlocked)
                  Icon(Icons.lock, color: AppColors.textHint.withValues(alpha: 0.5), size: 18)
                else
                  Text(
                    '${widget.level.id}',
                    style: AppTextStyles.headlineSmall.copyWith(
                      color: _diffColor,
                      fontSize: 16,
                    ),
                  ),
                if (widget.isCompleted || widget.isUnlocked) ...[
                  const SizedBox(height: 2),
                  Text(
                    '${widget.level.wordLength}L',
                    style: AppTextStyles.bodySmall.copyWith(fontSize: 10),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
