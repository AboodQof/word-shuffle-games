import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../data/models/game_state_model.dart';

class LetterTileWidget extends StatelessWidget {
  final LetterTile tile;
  final VoidCallback? onTap;
  final bool isSmall;
  final bool isWrongShake;

  const LetterTileWidget({
    super.key,
    required this.tile,
    this.onTap,
    this.isSmall = false,
    this.isWrongShake = false,
  });

  @override
  Widget build(BuildContext context) {
    if (tile.letter.isEmpty) return const SizedBox.shrink();

    final size = isSmall ? 48.0 : 56.0;

    return GestureDetector(
      onTap: tile.isPlaced ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: tile.isRevealed
              ? const LinearGradient(
                  colors: [AppColors.success, Color(0xFF27AE60)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : tile.isPlaced
                  ? const LinearGradient(
                      colors: [AppColors.tilePlaced, AppColors.primaryLight],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : const LinearGradient(
                      colors: [AppColors.tileActive, AppColors.primary],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: tile.isPlaced
              ? []
              : [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.4),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Center(
          child: Text(
            tile.letter,
            style: isSmall
                ? AppTextStyles.letterTileSmall.copyWith(
                    color: tile.isPlaced
                        ? Colors.white.withValues(alpha: 0.4)
                        : Colors.white,
                  )
                : AppTextStyles.letterTile.copyWith(
                    color: tile.isPlaced
                        ? Colors.white.withValues(alpha: 0.4)
                        : Colors.white,
                  ),
          ),
        ),
      )
          .animate(
            target: tile.isPlaced ? 0 : 1,
          )
          .scale(
            begin: const Offset(0.9, 0.9),
            end: const Offset(1.0, 1.0),
            duration: const Duration(milliseconds: 150),
          ),
    );
  }
}
