import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../constants/app_colors.dart';
import 'particle_field.dart';

/// Animated background with gradient mesh, glow orbs, and floating particles.
/// Wrap any page's body with this widget for a consistent animated background.
class AnimatedAppBackground extends StatelessWidget {
  final Widget child;
  final Color primaryGlow;
  final Color secondaryGlow;
  final int particleCount;

  const AnimatedAppBackground({
    super.key,
    required this.child,
    this.primaryGlow = AppColors.primary,
    this.secondaryGlow = AppColors.neonCyan,
    this.particleCount = 15,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      child: Stack(
        children: [
          // ── Gradient mesh background ──
          Positioned.fill(
            child: CustomPaint(
              painter: _MeshGradientPainter(
                color1: primaryGlow,
                color2: secondaryGlow,
              ),
            ),
          ),

          // ── Top-right animated glow orb ──
          Positioned(
            top: -80,
            right: -60,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: primaryGlow.withValues(alpha: 0.10),
                ),
              ),
            ),
          )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scaleXY(begin: 1.0, end: 1.3, duration: 6.seconds, curve: Curves.easeInOut)
              .moveY(begin: 0, end: 25, duration: 7.seconds, curve: Curves.easeInOut),

          // ── Bottom-left animated glow orb ──
          Positioned(
            bottom: 60,
            left: -50,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 70, sigmaY: 70),
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: secondaryGlow.withValues(alpha: 0.06),
                ),
              ),
            ),
          )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scaleXY(begin: 1.0, end: 1.25, duration: 8.seconds, curve: Curves.easeInOut)
              .moveX(begin: 0, end: 35, duration: 9.seconds, curve: Curves.easeInOut),

          // ── Center subtle accent glow ──
          Positioned(
            top: MediaQuery.of(context).size.height * 0.4,
            left: MediaQuery.of(context).size.width * 0.3,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 100, sigmaY: 100),
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.accent.withValues(alpha: 0.03),
                ),
              ),
            ),
          )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scaleXY(begin: 0.8, end: 1.2, duration: 10.seconds, curve: Curves.easeInOut),

          // ── Floating particles ──
          Positioned.fill(
            child: IgnorePointer(
              child: ParticleField(
                particleCount: particleCount,
                color: Colors.white,
                maxSize: 2.0,
                minSize: 0.8,
              ),
            ),
          ),

          // ── Actual page content ──
          child,
        ],
      ),
    );
  }
}

/// Subtle gradient mesh painter for the background.
class _MeshGradientPainter extends CustomPainter {
  final Color color1;
  final Color color2;

  _MeshGradientPainter({required this.color1, required this.color2});

  @override
  void paint(Canvas canvas, Size size) {
    // Very subtle radial gradients at different positions
    final paint1 = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.5, -0.8),
        radius: 1.2,
        colors: [
          color1.withValues(alpha: 0.04),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final paint2 = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.7, 0.6),
        radius: 1.0,
        colors: [
          color2.withValues(alpha: 0.03),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint1);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint2);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
