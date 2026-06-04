import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../controllers/game_controller.dart';
import '../widgets/coin_display.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gameCtrl = Get.find<GameController>();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                // Top bar
                Padding(
                  padding: const EdgeInsets.only(top: 16, bottom: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Streak indicator
                      Obx(
                        () => _StreakBadge(streak: gameCtrl.currentStreak),
                      ),
                      // Coins
                      Obx(
                        () => CoinDisplay(coins: gameCtrl.coins),
                      ),
                    ],
                  ),
                ),

                const Spacer(flex: 1),

                // Logo + Title
                Column(
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.primary, AppColors.primaryLight],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(26),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.5),
                            blurRadius: 25,
                            spreadRadius: 3,
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Text('🔤', style: TextStyle(fontSize: 50)),
                      ),
                    )
                        .animate()
                        .scale(
                          begin: const Offset(0.8, 0.8),
                          duration: const Duration(milliseconds: 600),
                          curve: Curves.elasticOut,
                        )
                        .animate(
                          onPlay: (c) => c.repeat(reverse: true),
                        )
                        .moveY(
                          begin: 0,
                          end: -6,
                          duration: const Duration(milliseconds: 2000),
                          curve: Curves.easeInOut,
                        ),

                    const SizedBox(height: 20),

                    Text(
                      'WORD SHUFFLE',
                      style: AppTextStyles.displayMedium.copyWith(
                        color: AppColors.textPrimary,
                        letterSpacing: 3,
                        shadows: [
                          Shadow(
                            color: AppColors.primary.withValues(alpha: 0.6),
                            blurRadius: 15,
                          ),
                        ],
                      ),
                    ).animate().fadeIn(
                          duration: const Duration(milliseconds: 800),
                          delay: const Duration(milliseconds: 200),
                        ),

                    const SizedBox(height: 6),

                    Text(
                      'Unscramble • Discover • Win',
                      style: AppTextStyles.bodyMedium,
                    ).animate().fadeIn(
                          duration: const Duration(milliseconds: 600),
                          delay: const Duration(milliseconds: 400),
                        ),
                  ],
                ),

                const Spacer(flex: 2),

                // Buttons
                Column(
                  children: [
                    _MainButton(
                      label: '▶  PLAY',
                      gradient: AppColors.primaryGradient,
                      onTap: () => Get.toNamed('/levels'),
                    ).animate().slideY(
                          begin: 0.5,
                          end: 0,
                          duration: const Duration(milliseconds: 500),
                          delay: const Duration(milliseconds: 300),
                          curve: Curves.easeOut,
                        ),

                    const SizedBox(height: 14),

                    _MainButton(
                      label: '🌟  DAILY CHALLENGE',
                      gradient: AppColors.accentGradient,
                      textColor: const Color(0xFF1A1035),
                      onTap: () => Get.toNamed('/daily'),
                    ).animate().slideY(
                          begin: 0.5,
                          end: 0,
                          duration: const Duration(milliseconds: 500),
                          delay: const Duration(milliseconds: 400),
                          curve: Curves.easeOut,
                        ),

                    const SizedBox(height: 14),

                    _MainButton(
                      label: '⚙️  SETTINGS',
                      gradient: const LinearGradient(
                        colors: [AppColors.backgroundCard, AppColors.backgroundCardLight],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      onTap: () => Get.toNamed('/settings'),
                    ).animate().slideY(
                          begin: 0.5,
                          end: 0,
                          duration: const Duration(milliseconds: 500),
                          delay: const Duration(milliseconds: 500),
                          curve: Curves.easeOut,
                        ),
                  ],
                ),

                const Spacer(flex: 1),

                // Progress footer
                Obx(() {
                  final completed = gameCtrl.completedLevels.length;
                  final total = gameCtrl.allLevels.length;
                  final progress = completed / total;
                  return Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Progress',
                            style: AppTextStyles.bodySmall,
                          ),
                          Text(
                            '$completed / $total levels',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.accent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 8,
                          backgroundColor: AppColors.backgroundCard,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.accent,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StreakBadge extends StatelessWidget {
  final int streak;
  const _StreakBadge({required this.streak});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: streak > 0
              ? AppColors.warning.withValues(alpha: 0.6)
              : AppColors.textHint.withValues(alpha: 0.3),
          width: 1.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            streak > 0 ? '🔥' : '❄️',
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(width: 6),
          Text(
            '$streak day${streak == 1 ? '' : 's'}',
            style: AppTextStyles.bodySmall.copyWith(
              color: streak > 0 ? AppColors.warning : AppColors.textHint,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _MainButton extends StatefulWidget {
  final String label;
  final LinearGradient gradient;
  final Color textColor;
  final VoidCallback onTap;

  const _MainButton({
    required this.label,
    required this.gradient,
    this.textColor = Colors.white,
    required this.onTap,
  });

  @override
  State<_MainButton> createState() => _MainButtonState();
}

class _MainButtonState extends State<_MainButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            gradient: widget.gradient,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: widget.gradient.colors.first.withValues(alpha: 0.4),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Center(
            child: Text(
              widget.label,
              style: AppTextStyles.buttonLarge.copyWith(
                color: widget.textColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
