import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:confetti/confetti.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../controllers/game_controller.dart';

class VictoryScreen extends StatefulWidget {
  const VictoryScreen({super.key});

  @override
  State<VictoryScreen> createState() => _VictoryScreenState();
}

class _VictoryScreenState extends State<VictoryScreen> {
  late ConfettiController _confettiController;
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 4),
    );
    Future.delayed(
      const Duration(milliseconds: 300),
      () => _confettiController.play(),
    );

    // Auto-navigate to next level after 2.5 seconds
    Future.delayed(const Duration(milliseconds: 2500), () {
      if (mounted && !_isNavigating) {
        _isNavigating = true;
        final gameCtrl = Get.find<GameController>();
        final hasNextLevel = gameCtrl.currentLevelIndex < gameCtrl.allLevels.length - 1;
        if (hasNextLevel) {
          gameCtrl.goToNextLevel();
          Get.back();
        }
      }
    });
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gameCtrl = Get.find<GameController>();
    final level = gameCtrl.currentLevel;
    final coinsEarned = gameCtrl.lastCoinsEarned;
    final streakBonus = gameCtrl.streakBonus;
    final hasNextLevel = gameCtrl.currentLevelIndex < gameCtrl.allLevels.length - 1;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            // Confetti
            ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              emissionFrequency: 0.08,
              numberOfParticles: 25,
              maxBlastForce: 15,
              minBlastForce: 5,
              gravity: 0.2,
              colors: const [
                AppColors.accent,
                AppColors.accentLight,
                AppColors.primaryLight,
                AppColors.success,
                Colors.pinkAccent,
                Colors.cyanAccent,
              ],
            ),

            // Main content
            SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Trophy
                      const Text('🏆', style: TextStyle(fontSize: 80))
                          .animate()
                          .scale(
                            begin: const Offset(0.0, 0.0),
                            end: const Offset(1.0, 1.0),
                            duration: const Duration(milliseconds: 800),
                            curve: Curves.elasticOut,
                          ),

                      const SizedBox(height: 20),

                      // Title
                      Text(
                        'BRILLIANT!',
                        style: AppTextStyles.displayMedium.copyWith(
                          color: AppColors.accent,
                          shadows: [
                            Shadow(
                              color: AppColors.accent.withValues(alpha: 0.5),
                              blurRadius: 20,
                            ),
                          ],
                        ),
                      )
                          .animate()
                          .slideY(
                            begin: 0.5,
                            duration: const Duration(milliseconds: 600),
                            delay: const Duration(milliseconds: 200),
                            curve: Curves.easeOut,
                          )
                          .fadeIn(
                            duration: const Duration(milliseconds: 600),
                            delay: const Duration(milliseconds: 200),
                          ),

                      const SizedBox(height: 6),

                      Text(
                        'You solved Level ${level.id}!',
                        style: AppTextStyles.headlineSmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ).animate().fadeIn(
                            duration: const Duration(milliseconds: 600),
                            delay: const Duration(milliseconds: 400),
                          ),

                      const SizedBox(height: 8),

                      // The word
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 10),
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.5),
                              blurRadius: 20,
                            ),
                          ],
                        ),
                        child: Text(
                          level.word,
                          style: AppTextStyles.displaySmall.copyWith(
                            letterSpacing: 6,
                          ),
                        ),
                      )
                          .animate()
                          .scale(
                            begin: const Offset(0.8, 0.8),
                            duration: const Duration(milliseconds: 500),
                            delay: const Duration(milliseconds: 300),
                            curve: Curves.elasticOut,
                          )
                          .fadeIn(
                            duration: const Duration(milliseconds: 400),
                            delay: const Duration(milliseconds: 300),
                          ),

                      const SizedBox(height: 32),

                      // Coins earned card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.backgroundCard,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.accent.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'REWARDS',
                              style: AppTextStyles.bodySmall.copyWith(
                                letterSpacing: 2,
                                color: AppColors.textHint,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _RewardRow(
                              label: 'Level Complete',
                              coins: coinsEarned,
                              icon: '⭐',
                            ),
                            if (streakBonus > 0) ...[
                              const SizedBox(height: 8),
                              _RewardRow(
                                label: '🔥 Streak Bonus',
                                coins: streakBonus,
                                icon: '🔥',
                                isBonus: true,
                              ),
                            ],
                            const Divider(color: AppColors.backgroundCardLight),
                            _RewardRow(
                              label: 'Total Earned',
                              coins: coinsEarned + streakBonus,
                              icon: '🪙',
                              isTotal: true,
                            ),
                          ],
                        ),
                      )
                          .animate()
                          .slideY(
                            begin: 0.3,
                            duration: const Duration(milliseconds: 500),
                            delay: const Duration(milliseconds: 500),
                            curve: Curves.easeOut,
                          )
                          .fadeIn(
                            duration: const Duration(milliseconds: 500),
                            delay: const Duration(milliseconds: 500),
                          ),

                      const SizedBox(height: 28),

                      // Buttons
                      if (hasNextLevel)
                        _VictoryButton(
                          label: 'NEXT LEVEL  ▶',
                          gradient: AppColors.primaryGradient,
                          onTap: () {
                            if (_isNavigating) return;
                            setState(() => _isNavigating = true);
                            gameCtrl.goToNextLevel();
                            Get.back();
                          },
                        ),

                      const SizedBox(height: 12),

                      _VictoryButton(
                        label: 'LEVEL SELECT',
                        gradient: const LinearGradient(
                          colors: [AppColors.backgroundCard, AppColors.backgroundCardLight],
                        ),
                        onTap: () {
                          if (_isNavigating) return;
                          setState(() => _isNavigating = true);
                          Get.offAllNamed('/levels');
                        },
                      ),

                      const SizedBox(height: 12),

                      _VictoryButton(
                        label: '🔁  REPLAY LEVEL',
                        gradient: const LinearGradient(
                          colors: [AppColors.backgroundCard, AppColors.backgroundCardLight],
                        ),
                        onTap: () {
                          if (_isNavigating) return;
                          setState(() => _isNavigating = true);
                          gameCtrl.resetLevel();
                          Get.back();
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RewardRow extends StatelessWidget {
  final String label;
  final int coins;
  final String icon;
  final bool isBonus;
  final bool isTotal;

  const _RewardRow({
    required this.label,
    required this.coins,
    required this.icon,
    this.isBonus = false,
    this.isTotal = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          isBonus || isTotal ? label : '⭐  $label',
          style: isTotal
              ? AppTextStyles.bodyLarge
              : AppTextStyles.bodyMedium,
        ),
        Row(
          children: [
            Text('🪙 ', style: TextStyle(fontSize: isTotal ? 18 : 14)),
            Text(
              '+$coins',
              style: isTotal
                  ? AppTextStyles.coinText
                  : AppTextStyles.bodyMedium.copyWith(
                      color: isBonus ? AppColors.warning : AppColors.accent,
                      fontWeight: FontWeight.w700,
                    ),
            ),
          ],
        ),
      ],
    );
  }
}

class _VictoryButton extends StatefulWidget {
  final String label;
  final LinearGradient gradient;
  final VoidCallback onTap;

  const _VictoryButton({
    required this.label,
    required this.gradient,
    required this.onTap,
  });

  @override
  State<_VictoryButton> createState() => _VictoryButtonState();
}

class _VictoryButtonState extends State<_VictoryButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          width: double.infinity,
          height: 52,
          decoration: BoxDecoration(
            gradient: widget.gradient,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: widget.gradient.colors.first.withValues(alpha: 0.4),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Center(
            child: Text(widget.label, style: AppTextStyles.button),
          ),
        ),
      ),
    );
  }
}

/// Helper to delay without BuildContext
class DispatcherFuture {
  static Future<void> delayed(Duration d, VoidCallback callback) async {
    await Future.delayed(d);
    callback();
  }
}
