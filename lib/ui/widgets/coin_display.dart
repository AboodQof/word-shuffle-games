import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';

class CoinDisplay extends StatelessWidget {
  final int coins;
  final bool isCompact;

  const CoinDisplay({super.key, required this.coins, this.isCompact = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 10 : 14,
        vertical: isCompact ? 6 : 8,
      ),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.5),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.withValues(alpha: 0.2),
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('🪙', style: TextStyle(fontSize: isCompact ? 14 : 18)),
          const SizedBox(width: 6),
          Text(
            '$coins',
            style: isCompact
                ? AppTextStyles.coinText.copyWith(fontSize: 14)
                : AppTextStyles.coinText,
          ),
        ],
      ),
    );
  }
}
