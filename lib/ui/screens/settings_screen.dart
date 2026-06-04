import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../controllers/settings_controller.dart';
import '../../controllers/game_controller.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settingsCtrl = Get.find<SettingsController>();
    final gameCtrl = Get.find<GameController>();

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
                      icon: const Icon(Icons.arrow_back_ios_new,
                          color: AppColors.textPrimary),
                      onPressed: () => Get.back(),
                    ),
                    Expanded(
                      child: Text(
                        'Settings',
                        style: AppTextStyles.headlineLarge,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),

              // Settings content
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  children: [
                    const SizedBox(height: 16),

                    const _SectionHeader('Game Progress'),
                    const SizedBox(height: 12),

                    Obx(() {
                      final completed = gameCtrl.completedLevels.length;
                      final total = gameCtrl.allLevels.length;
                      final coins = gameCtrl.coins;
                      final streak = gameCtrl.currentStreak;
                      return _StatCard(
                        stats: [
                          _StatItem('Levels Completed', '$completed / $total', '📊'),
                          _StatItem('Coins', '$coins', '🪙'),
                          _StatItem('Current Streak', '$streak days', '🔥'),
                        ],
                      );
                    }),

                    const SizedBox(height: 24),

                    const _SectionHeader('Danger Zone'),

                    _DangerButton(
                      label: 'Reset All Progress',
                      icon: '⚠️',
                      onTap: () => _confirmReset(context, settingsCtrl, gameCtrl),
                    ),

                    const SizedBox(height: 32),

                    const _SectionHeader('About'),

                    const _InfoCard(
                      items: [
                        _InfoItem('Game', 'Word Shuffle'),
                        _InfoItem('Version', '1.0.0'),
                        _InfoItem('Levels', '110+'),
                        _InfoItem('Storage', 'Local only'),
                        _InfoItem('Internet', 'Not required'),
                      ],
                    ),

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmReset(
    BuildContext context,
    SettingsController settingsCtrl,
    GameController gameCtrl,
  ) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Reset Progress?', style: AppTextStyles.headlineMedium),
        content: Text(
          'This will erase ALL progress, coins, and streak data. This cannot be undone!',
          style: AppTextStyles.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: AppTextStyles.button.copyWith(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            onPressed: () async {
              Navigator.pop(context);
              await gameCtrl.resetProgress();
              HapticFeedback.mediumImpact();
              Get.snackbar(
                '✅ Done',
                'All progress has been reset.',
                backgroundColor: AppColors.backgroundCard,
                colorText: AppColors.textPrimary,
                duration: const Duration(seconds: 2),
              );
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title.toUpperCase(),
        style: AppTextStyles.bodySmall.copyWith(
          letterSpacing: 2,
          color: AppColors.accent,
          fontWeight: FontWeight.w800,
        ),
      ),
    ).animate().fadeIn(duration: const Duration(milliseconds: 400));
  }
}

class _ToggleTile extends StatelessWidget {
  final String icon;
  final String label;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleTile({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.textHint.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyles.bodyLarge),
                Text(subtitle, style: AppTextStyles.bodySmall),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeTrackColor: AppColors.accent.withValues(alpha: 0.3),
            inactiveThumbColor: AppColors.accent,
          ),
        ],
      ),
    ).animate().slideX(
          begin: 0.2,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOut,
        );
  }
}

class _StatCard extends StatelessWidget {
  final List<_StatItem> stats;
  const _StatCard({required this.stats});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.textHint.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: stats
            .map((s) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Text(s.icon, style: const TextStyle(fontSize: 18)),
                      const SizedBox(width: 12),
                      Expanded(child: Text(s.label, style: AppTextStyles.bodyMedium)),
                      Text(
                        s.value,
                        style: AppTextStyles.bodyLarge.copyWith(
                          color: AppColors.accent,
                        ),
                      ),
                    ],
                  ),
                ))
            .toList(),
      ),
    );
  }
}

class _StatItem {
  final String label;
  final String value;
  final String icon;
  const _StatItem(this.label, this.value, this.icon);
}

class _DangerButton extends StatelessWidget {
  final String label;
  final String icon;
  final VoidCallback onTap;

  const _DangerButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.error.withValues(alpha: 0.4),
          ),
        ),
        child: Row(
          children: [
            Text(icon, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 12),
            Text(
              label,
              style: AppTextStyles.bodyLarge.copyWith(color: AppColors.error),
            ),
            const Spacer(),
            const Icon(Icons.chevron_right, color: AppColors.error),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final List<_InfoItem> items;
  const _InfoCard({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.textHint.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: items
            .map((item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(item.label, style: AppTextStyles.bodyMedium),
                      Text(
                        item.value,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ))
            .toList(),
      ),
    );
  }
}

class _InfoItem {
  final String label;
  final String value;
  const _InfoItem(this.label, this.value);
}
