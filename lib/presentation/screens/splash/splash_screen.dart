import 'package:flutter/material.dart';
import 'package:h2ko_game/core/theme/app_theme.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const RadialGradient(
                  colors: [AppColors.primary, AppColors.primaryDark],
                ),
                boxShadow: [
                  BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 30, spreadRadius: 5),
                ],
              ),
              child: const Center(
                child: Text('H2KO', style: TextStyle(
                  fontSize: 28, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 3,
                )),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: 40,
              child: LinearProgressIndicator(
                backgroundColor: AppColors.surfaceLight,
                valueColor: const AlwaysStoppedAnimation(AppColors.primary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
