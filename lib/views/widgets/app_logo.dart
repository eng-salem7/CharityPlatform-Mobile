import 'package:flutter/material.dart';

class AppLogo extends StatelessWidget {
  final double size;
  final bool showGlow;

  const AppLogo({
    super.key,
    this.size = 88,
    this.showGlow = true,
  });

  @override
  Widget build(BuildContext context) {
    final double radius = size * 0.28;
    final double iconSize = size * 0.54;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0F766E), // Deep Teal
            Color(0xFF0D9488), // Primary Teal
            Color(0xFF14B8A6), // Bright Emerald
          ],
        ),
        boxShadow: showGlow
            ? [
                BoxShadow(
                  color: const Color(0xFF0D9488).withAlpha(100),
                  blurRadius: size * 0.35,
                  offset: Offset(0, size * 0.12),
                  spreadRadius: 1,
                ),
                BoxShadow(
                  color: Colors.black.withAlpha(40),
                  blurRadius: size * 0.15,
                  offset: Offset(0, size * 0.05),
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Glassmorphism subtle top-left reflection highlight
            Positioned(
              top: -size * 0.2,
              left: -size * 0.2,
              child: Container(
                width: size * 0.85,
                height: size * 0.85,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.white.withAlpha(90),
                      Colors.white.withAlpha(0),
                    ],
                  ),
                ),
              ),
            ),

            // Background subtle aura ring
            Container(
              width: size * 0.74,
              height: size * 0.74,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withAlpha(40),
                  width: 1.5,
                ),
              ),
            ),

            // Core White Charity Icon from Screenshot (Hand Holding Heart)
            Center(
              child: ShaderMask(
                shaderCallback: (Rect bounds) {
                  return const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white,
                      Color(0xFFF8FAFC),
                      Color(0xFFE2E8F0),
                    ],
                  ).createShader(bounds);
                },
                child: Icon(
                  Icons.volunteer_activism_rounded,
                  size: iconSize,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
