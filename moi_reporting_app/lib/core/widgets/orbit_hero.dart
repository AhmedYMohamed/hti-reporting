import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_tokens.dart';

class OrbitHero extends StatelessWidget {
  final double height;
  final double moonAngle;
  final Widget child;

  const OrbitHero({
    super.key,
    required this.height,
    this.moonAngle = 0.85,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    const outerSize = 300.0;
    const innerSize = 220.0;
    const outerLeft = -60.0;
    const outerTop = -40.0;
    const moonSize = 10.0;
    final radius = outerSize / 2;
    final moonX = outerLeft + radius + radius * math.cos(moonAngle) - moonSize / 2;
    final moonY = outerTop + radius + radius * math.sin(moonAngle) - moonSize / 2;

    return ClipRRect(
      borderRadius: const BorderRadius.only(
        bottomLeft: Radius.circular(AppTokens.radiusHero),
        bottomRight: Radius.circular(AppTokens.radiusHero),
      ),
      child: Container(
        height: height,
        width: double.infinity,
        decoration: const BoxDecoration(gradient: AppTokens.heroGradient),
        child: Stack(
          children: [
            Positioned(
              left: outerLeft,
              top: outerTop,
              child: Container(
                width: outerSize,
                height: outerSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withValues(alpha: 0.14), width: 1.5),
                ),
              ),
            ),
            Positioned(
              left: -AppTokens.s20,
              top: 0,
              child: Container(
                width: innerSize,
                height: innerSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withValues(alpha: 0.10), width: 1.5),
                ),
              ),
            ),
            Positioned(
              left: moonX,
              top: moonY,
              child: Container(
                width: moonSize,
                height: moonSize,
                decoration: const BoxDecoration(
                  color: AppTokens.yellow,
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: AppTokens.yellow, blurRadius: 14)],
                ),
              ),
            ),
            SafeArea(
              bottom: false,
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}
