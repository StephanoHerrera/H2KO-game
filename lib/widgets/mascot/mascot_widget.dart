import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:h2ko_game/data/models/mascot_visual_state.dart';
import 'package:h2ko_game/data/models/game_state.dart';
import 'package:h2ko_game/core/services/mascot_service.dart';
import 'package:h2ko_game/core/theme/app_theme.dart';
import 'package:h2ko_game/widgets/mascot/drop_painter.dart';
import 'package:h2ko_game/widgets/mascot/power_up_painter.dart';
import 'package:h2ko_game/widgets/mascot/hat_painter.dart';

class MascotWidget extends StatefulWidget {
  final MascotVisualState visualState;
  final GameState gameState;

  const MascotWidget({super.key, required this.visualState, required this.gameState});

  @override
  State<MascotWidget> createState() => _MascotWidgetState();
}

class _MascotWidgetState extends State<MascotWidget> with TickerProviderStateMixin {
  late final AnimationController _bounceController;
  late final AnimationController _powerUpController;
  late final AnimationController _particleController;

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(vsync: this, duration: const Duration(milliseconds: 2000))..repeat(reverse: true);
    _powerUpController = AnimationController(vsync: this, duration: const Duration(milliseconds: 3000))..repeat();
    _particleController = AnimationController(vsync: this, duration: const Duration(milliseconds: 4000))..repeat();
  }

  @override
  void dispose() {
    _bounceController.dispose();
    _powerUpController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vs = widget.visualState;
    final gs = widget.gameState;
    final powerUps = vs.activePowerUps;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _StreakCounter(streak: gs.currentStreak),
        const SizedBox(height: 8),
        Flexible(
          child: AspectRatio(
            aspectRatio: 0.75,
            child: AnimatedBuilder(
              animation: Listenable.merge([_bounceController, _powerUpController, _particleController]),
              builder: (context, _) {
                final bounceVal = math.sin(_bounceController.value * math.pi);
                final bounceAmount = vs.powerLevel >= 3 ? 4.0 : 2.0;
                final bounce = bounceVal * bounceAmount;

                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    if (powerUps.contains(MascotService.powerUpGoldenAura))
                      Positioned.fill(child: CustomPaint(
                        painter: GoldenAuraPainter(pulse: math.sin(_powerUpController.value * math.pi * 2) * 0.5 + 0.5),
                      )),
                    if (powerUps.contains(MascotService.powerUpWaterRipple))
                      Positioned.fill(child: CustomPaint(
                        painter: WaterRipplePainter(phase: _powerUpController.value),
                      )),
                    Positioned.fill(child: CustomPaint(
                      painter: DropPainter(
                        mood: vs.mood,
                        bounceOffset: bounce,
                        powerLevel: vs.powerLevel,
                        hasGoldenDrop: powerUps.contains(MascotService.powerUpGoldenDrop),
                        skinId: vs.skinId,
                      ),
                    )),
                    Positioned.fill(child: CustomPaint(
                      painter: HatPainter(hatId: vs.hatId, bounceOffset: bounce),
                    )),
                    if (powerUps.contains(MascotService.powerUpWaterCrown))
                      Positioned.fill(child: Transform.translate(
                        offset: Offset(0, bounce),
                        child: CustomPaint(painter: WaterCrownPainter(
                          shimmer: math.sin(_powerUpController.value * math.pi * 2) * 0.5 + 0.5,
                        )),
                      )),
                    if (powerUps.contains(MascotService.powerUpSparkle))
                      Positioned.fill(child: CustomPaint(
                        painter: SparklePainter(phase: _particleController.value),
                      )),
                    if (powerUps.contains(MascotService.powerUpSunriseBadge) ||
                        powerUps.contains(MascotService.powerUpMoonBadge))
                      Positioned.fill(child: Transform.translate(
                        offset: Offset(0, bounce),
                        child: CustomPaint(painter: BadgePainter(
                          isSunrise: powerUps.contains(MascotService.powerUpSunriseBadge),
                          isMoon: powerUps.contains(MascotService.powerUpMoonBadge),
                        )),
                      )),
                    if (vs.mood == MascotMood.sleeping)
                      Positioned(right: 0, top: 0, child: _ZzzWidget(phase: _particleController.value)),
                    if (vs.powerLevel >= 4)
                      Positioned.fill(child: _FloatingParticles(phase: _particleController.value, golden: vs.powerLevel >= 5)),
                  ],
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        _HydrationBar(percent: vs.hydrationPercent, goalCompleted: vs.mood == MascotMood.celebrating),
        if (gs.freezesAvailable > 0) ...[
          const SizedBox(height: 8),
          _FreezeIndicator(count: gs.freezesAvailable),
        ],
      ],
    );
  }
}

class _StreakCounter extends StatelessWidget {
  final int streak;
  const _StreakCounter({required this.streak});

  @override
  Widget build(BuildContext context) {
    if (streak == 0) return const SizedBox.shrink();
    final Color fireColor;
    if (streak >= 30) { fireColor = AppColors.coinGold; }
    else if (streak >= 7) { fireColor = AppColors.primary; }
    else { fireColor = Colors.orange.shade600; }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: fireColor.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.local_fire_department, color: fireColor, size: 20),
        const SizedBox(width: 4),
        Text('$streak', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: fireColor)),
        const SizedBox(width: 4),
        Text(streak == 1 ? 'dia' : 'dias',
            style: TextStyle(fontSize: 13, color: fireColor.withValues(alpha: 0.8))),
      ]),
    );
  }
}

class _HydrationBar extends StatelessWidget {
  final int percent;
  final bool goalCompleted;
  const _HydrationBar({required this.percent, required this.goalCompleted});

  @override
  Widget build(BuildContext context) {
    final color = goalCompleted ? AppColors.success : AppColors.primary;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        if (goalCompleted) ...[
          Icon(Icons.check_circle, color: AppColors.success, size: 16),
          const SizedBox(width: 4),
        ],
        Text('$percent%', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
      ]),
      const SizedBox(height: 4),
      SizedBox(height: 10, width: 180, child: ClipRRect(
        borderRadius: BorderRadius.circular(5),
        child: LinearProgressIndicator(
          value: percent / 100.0,
          backgroundColor: color.withValues(alpha: 0.15),
          valueColor: AlwaysStoppedAnimation(color),
        ),
      )),
    ]);
  }
}

class _FreezeIndicator extends StatelessWidget {
  final int count;
  const _FreezeIndicator({required this.count});

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: List.generate(count, (i) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.ac_unit, size: 14, color: AppColors.primary),
            SizedBox(width: 2),
            Text('Freeze', style: TextStyle(fontSize: 11, color: AppColors.primary)),
          ]),
        ),
      );
    }));
  }
}

class _ZzzWidget extends StatelessWidget {
  final double phase;
  const _ZzzWidget({required this.phase});

  @override
  Widget build(BuildContext context) {
    return Column(mainAxisSize: MainAxisSize.min, children: List.generate(3, (i) {
      final p = (phase + i * 0.3) % 1.0;
      final opacity = (math.sin(p * math.pi) * 0.7).clamp(0.0, 1.0);
      final offset = p * -20;
      final size = 10.0 + i * 4.0;
      return Transform.translate(
        offset: Offset(i * 6.0, offset),
        child: Opacity(opacity: opacity, child: Text('z',
          style: TextStyle(fontSize: size, fontWeight: FontWeight.bold,
              color: AppColors.primary.withValues(alpha: 0.6), fontStyle: FontStyle.italic),
        )),
      );
    }));
  }
}

class _FloatingParticles extends StatelessWidget {
  final double phase;
  final bool golden;
  const _FloatingParticles({required this.phase, required this.golden});

  @override
  Widget build(BuildContext context) => CustomPaint(painter: _ParticlePainter(phase: phase, golden: golden));
}

class _ParticlePainter extends CustomPainter {
  final double phase;
  final bool golden;
  _ParticlePainter({required this.phase, required this.golden});

  @override
  void paint(Canvas canvas, Size size) {
    final rng = math.Random(7);
    final color = golden ? AppColors.coinGold : AppColors.secondary;
    final cx = size.width / 2;
    final area = size.width * 0.45;
    for (int i = 0; i < 6; i++) {
      final angle = rng.nextDouble() * math.pi * 2;
      final dist = area * 0.5 + rng.nextDouble() * area * 0.5;
      final p = (phase + i * 0.167) % 1.0;
      final yOff = (1.0 - p) * size.height * 0.4;
      final opacity = math.sin(p * math.pi) * 0.5;
      if (opacity < 0.05) continue;
      canvas.drawCircle(
        Offset(cx + math.cos(angle) * dist, size.height * 0.7 - yOff),
        2.0 + rng.nextDouble() * 2,
        Paint()..color = color.withValues(alpha: opacity),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter old) => old.phase != phase;
}
