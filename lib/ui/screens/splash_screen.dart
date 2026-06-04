import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/app_constants.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _particleController;

  @override
  void initState() {
    super.initState();
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    Future.delayed(
      Duration(milliseconds: AppConstants.splashDurationMs),
      () => Get.offAllNamed('/home'),
    );
  }

  @override
  void dispose() {
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: Stack(
          children: [
            // Background floating letters
            ...List.generate(12, (i) => _FloatingLetter(index: i)),
            // Main content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo
                  Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.primary, AppColors.primaryLight],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.5),
                          blurRadius: 30,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Text('🔤', style: TextStyle(fontSize: 56)),
                    ),
                  )
                      .animate()
                      .scale(
                        begin: const Offset(0.3, 0.3),
                        end: const Offset(1.0, 1.0),
                        duration: const Duration(milliseconds: 700),
                        curve: Curves.elasticOut,
                      )
                      .fadeIn(duration: const Duration(milliseconds: 400)),

                  const SizedBox(height: 32),

                  // Title
                  Text(
                    'WORD',
                    style: AppTextStyles.displayLarge.copyWith(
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
                        end: 0,
                        duration: const Duration(milliseconds: 600),
                        delay: const Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                      )
                      .fadeIn(
                        duration: const Duration(milliseconds: 600),
                        delay: const Duration(milliseconds: 300),
                      ),

                  Text(
                    'SHUFFLE',
                    style: AppTextStyles.displayLarge.copyWith(
                      color: AppColors.textPrimary,
                      shadows: [
                        Shadow(
                          color: AppColors.primaryLight.withValues(alpha: 0.5),
                          blurRadius: 20,
                        ),
                      ],
                    ),
                  )
                      .animate()
                      .slideY(
                        begin: 0.5,
                        end: 0,
                        duration: const Duration(milliseconds: 600),
                        delay: const Duration(milliseconds: 450),
                        curve: Curves.easeOut,
                      )
                      .fadeIn(
                        duration: const Duration(milliseconds: 600),
                        delay: const Duration(milliseconds: 450),
                      ),

                  const SizedBox(height: 16),

                  Text(
                    'Unscramble the words!',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  )
                      .animate()
                      .fadeIn(
                        duration: const Duration(milliseconds: 600),
                        delay: const Duration(milliseconds: 700),
                      ),

                  const SizedBox(height: 60),

                  // Loading dots
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      3,
                      (i) => Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.accent,
                          shape: BoxShape.circle,
                        ),
                      )
                          .animate(
                            onPlay: (c) => c.repeat(reverse: true),
                          )
                          .scaleXY(
                            begin: 0.5,
                            end: 1.0,
                            duration: const Duration(milliseconds: 600),
                            delay: Duration(milliseconds: i * 200),
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FloatingLetter extends StatelessWidget {
  final int index;
  static const letters = [
    'A', 'B', 'C', 'D', 'E', 'F',
    'G', 'H', 'I', 'J', 'K', 'L'
  ];
  static const positions = [
    [0.05, 0.1], [0.85, 0.05], [0.15, 0.75], [0.78, 0.8],
    [0.5, 0.03], [0.02, 0.45], [0.9, 0.4], [0.35, 0.88],
    [0.65, 0.92], [0.22, 0.22], [0.7, 0.2], [0.48, 0.65],
  ];

  const _FloatingLetter({required this.index});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final pos = positions[index];

    return Positioned(
      left: pos[0] * size.width,
      top: pos[1] * size.height,
      child: Text(
        letters[index],
        style: TextStyle(
          fontSize: 24 + (index % 3) * 8,
          fontWeight: FontWeight.w900,
          color: AppColors.primaryLight.withValues(alpha: 0.15),
        ),
      )
          .animate(
            onPlay: (c) => c.repeat(reverse: true),
          )
          .moveY(
            begin: 0,
            end: -15,
            duration: Duration(milliseconds: 2000 + index * 300),
            curve: Curves.easeInOut,
          )
          .fadeIn(
            duration: const Duration(milliseconds: 800),
            delay: Duration(milliseconds: index * 100),
          ),
    );
  }
}
