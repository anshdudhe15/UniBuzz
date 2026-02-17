import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';

/// Animated floating tag cloud. Tags drift across the screen
/// with sizes based on "popularity". Tap a tag to filter.
class TrendingTags extends StatefulWidget {
  final ValueChanged<String> onTagTap;

  const TrendingTags({super.key, required this.onTagTap});

  @override
  State<TrendingTags> createState() => _TrendingTagsState();
}

class _TrendingTagsState extends State<TrendingTags>
    with SingleTickerProviderStateMixin {
  late final AnimationController _driftController;

  static const _tags = <_TagData>[
    _TagData('#AI', 1.0, AppColors.neonCyan),
    _TagData('#Hackathon', 0.9, AppColors.accent),
    _TagData('#RoboWars', 0.65, AppColors.neonPink),
    _TagData('#Dance', 0.75, AppColors.neonPurple),
    _TagData('#CodeSprint', 0.8, AppColors.primary),
    _TagData('#StartupPitch', 0.55, AppColors.neonCyan),
    _TagData('#Cricket', 0.7, AppColors.accent),
    _TagData('#Gaming', 0.85, AppColors.neonPink),
    _TagData('#Workshop', 0.5, AppColors.primary),
    _TagData('#Music', 0.6, AppColors.neonPurple),
    _TagData('#Design', 0.45, AppColors.neonCyan),
    _TagData('#Debate', 0.4, AppColors.accent),
  ];

  late final List<_FloatingTag> _floatingTags;
  final _rng = Random(99);

  @override
  void initState() {
    super.initState();
    _driftController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    // Randomize initial positions
    _floatingTags = _tags.map((tag) {
      return _FloatingTag(
        tag: tag,
        x: _rng.nextDouble(),
        y: _rng.nextDouble(),
        speedX: (_rng.nextDouble() - 0.5) * 0.02,
        speedY: (_rng.nextDouble() - 0.5) * 0.015,
        phase: _rng.nextDouble() * 2 * pi,
      );
    }).toList();
  }

  @override
  void dispose() {
    _driftController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 22, bottom: 14),
          child: Text(
            'THE BUZZ MAP',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.35),
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.8,
            ),
          ),
        ),
        SizedBox(
          height: 160,
          child: AnimatedBuilder(
            animation: _driftController,
            builder: (context, _) {
              return LayoutBuilder(
                builder: (context, constraints) {
                  final w = constraints.maxWidth;
                  final h = constraints.maxHeight;
                  final t = _driftController.value;

                  return Stack(
                    clipBehavior: Clip.hardEdge,
                    children: _floatingTags.map((ft) {
                      // Sine-wave drift
                      final xPos = ((ft.x + sin(t * 2 * pi + ft.phase) * 0.08 + t * ft.speedX * 3) % 1.0) * (w - 100) + 10;
                      final yPos = ((ft.y + cos(t * 2 * pi + ft.phase * 1.3) * 0.06) % 1.0) * (h - 40) + 5;
                      final scale = 0.7 + ft.tag.popularity * 0.5;
                      final opacity = 0.4 + ft.tag.popularity * 0.5;

                      return Positioned(
                        left: xPos,
                        top: yPos,
                        child: GestureDetector(
                          onTap: () {
                            HapticFeedback.lightImpact();
                            widget.onTagTap(ft.tag.label);
                          },
                          child: Transform.scale(
                            scale: scale,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                color: ft.tag.color.withValues(alpha: 0.08),
                                border: Border.all(
                                  color: ft.tag.color.withValues(alpha: 0.25),
                                  width: 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: ft.tag.color.withValues(alpha: 0.1),
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                              child: Text(
                                ft.tag.label,
                                style: GoogleFonts.poppins(
                                  color: ft.tag.color.withValues(alpha: opacity),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _TagData {
  final String label;
  final double popularity; // 0..1
  final Color color;
  const _TagData(this.label, this.popularity, this.color);
}

class _FloatingTag {
  final _TagData tag;
  final double x, y, speedX, speedY, phase;
  const _FloatingTag({
    required this.tag,
    required this.x,
    required this.y,
    required this.speedX,
    required this.speedY,
    required this.phase,
  });
}
