import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/app_constants.dart';

class HintBar extends StatelessWidget {
  final int coins;
  final VoidCallback? onRevealLetter;
  final VoidCallback? onRemoveWrong;
  final VoidCallback? onSkipLevel;

  const HintBar({
    super.key,
    required this.coins,
    this.onRevealLetter,
    this.onRemoveWrong,
    this.onSkipLevel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.textHint.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _HintButton(
            icon: '🔍',
            label: 'Reveal',
            cost: AppConstants.hintRevealLetterCost,
            canAfford: coins >= AppConstants.hintRevealLetterCost,
            onTap: onRevealLetter,
          ),
          _divider(),
          _HintButton(
            icon: '✂️',
            label: 'Remove',
            cost: AppConstants.hintRemoveWrongCost,
            canAfford: coins >= AppConstants.hintRemoveWrongCost,
            onTap: onRemoveWrong,
          ),
          _divider(),
          _HintButton(
            icon: '⏭️',
            label: 'Skip',
            cost: AppConstants.hintSkipLevelCost,
            canAfford: coins >= AppConstants.hintSkipLevelCost,
            onTap: onSkipLevel,
          ),
        ],
      ),
    );
  }

  Widget _divider() => Container(
        width: 1,
        height: 40,
        color: AppColors.textHint.withValues(alpha: 0.2),
      );
}

class _HintButton extends StatelessWidget {
  final String icon;
  final String label;
  final int cost;
  final bool canAfford;
  final VoidCallback? onTap;

  const _HintButton({
    required this.icon,
    required this.label,
    required this.cost,
    required this.canAfford,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: canAfford ? onTap : null,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: canAfford ? 1.0 : 0.4,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(icon, style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 2),
            Text(label, style: AppTextStyles.bodySmall),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('🪙', style: TextStyle(fontSize: 10)),
                const SizedBox(width: 2),
                Text(
                  '$cost',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: canAfford ? AppColors.accent : AppColors.textHint,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
