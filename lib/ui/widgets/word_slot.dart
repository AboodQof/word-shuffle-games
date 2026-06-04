import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';

class WordSlot extends StatelessWidget {
  final String? letter;
  final bool isCorrect;
  final bool isWrong;
  final VoidCallback? onTap;
  final bool isSmall;

  const WordSlot({
    super.key,
    this.letter,
    this.isCorrect = false,
    this.isWrong = false,
    this.onTap,
    this.isSmall = false,
  });

  @override
  Widget build(BuildContext context) {
    final size = isSmall ? 44.0 : 56.0;
    final isEmpty = letter == null;
    final hasLetter = !isEmpty;

    Color borderColor;
    Color bgColor;
    List<BoxShadow> shadow = [];

    if (isCorrect) {
      borderColor = AppColors.success;
      bgColor = AppColors.success.withValues(alpha: 0.2);
      shadow = [
        BoxShadow(
          color: AppColors.success.withValues(alpha: 0.4),
          blurRadius: 10,
          spreadRadius: 2,
        )
      ];
    } else if (isWrong) {
      borderColor = AppColors.error;
      bgColor = AppColors.error.withValues(alpha: 0.2);
    } else if (hasLetter) {
      borderColor = AppColors.primaryLight;
      bgColor = AppColors.backgroundCardLight;
    } else {
      borderColor = AppColors.textHint.withValues(alpha: 0.5);
      bgColor = AppColors.tileEmpty;
    }

    return GestureDetector(
      onTap: hasLetter ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: borderColor,
            width: hasLetter ? 2 : 1.5,
          ),
          boxShadow: shadow,
        ),
        child: Center(
          child: hasLetter
              ? Text(
                  letter!,
                  style: isSmall
                      ? AppTextStyles.letterTileSmall.copyWith(
                          color: isCorrect ? AppColors.success : AppColors.textPrimary,
                        )
                      : AppTextStyles.letterTile.copyWith(
                          color: isCorrect ? AppColors.success : AppColors.textPrimary,
                        ),
                )
                  .animate(key: ValueKey(letter))
                  .scale(
                    begin: const Offset(0.5, 0.5),
                    end: const Offset(1.0, 1.0),
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.elasticOut,
                  )
              : Container(
                  width: size * 0.4,
                  height: 2,
                  color: borderColor.withValues(alpha: 0.5),
                ),
        ),
      ),
    );
  }
}
