import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// Mood / energy selector with animated gradient orbs.
/// Each orb pulses with a unique color and selecting one
/// filters the entire Discover page below.
class VibeSelector extends StatefulWidget {
  final ValueChanged<String?> onVibeChanged;
  final String? selectedVibe;

  const VibeSelector({
    super.key,
    required this.onVibeChanged,
    this.selectedVibe,
  });

  @override
  State<VibeSelector> createState() => _VibeSelectorState();
}

class _VibeSelectorState extends State<VibeSelector>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  static const _vibes = <_VibeData>[
    _VibeData('COMPETE', Icons.local_fire_department_rounded, [Color(0xFFFF6B35), Color(0xFFFF3D00)]),
    _VibeData('CREATE', Icons.palette_rounded, [Color(0xFFD84DFF), Color(0xFF9B5FFF)]),
    _VibeData('LEARN', Icons.auto_stories_rounded, [Color(0xFF00E5FF), Color(0xFF0091EA)]),
    _VibeData('CONNECT', Icons.people_alt_rounded, [Color(0xFF00E676), Color(0xFF00C853)]),
    _VibeData('CHILL', Icons.spa_rounded, [Color(0xFF26C6DA), Color(0xFF00897B)]),
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Center(
            child: Text(
              'PICK YOUR ENERGY',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.35),
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.8,
              ),
            ),
          ),
        ),
        SizedBox(
          height: 80,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _vibes.length,
            itemBuilder: (context, index) {
              final vibe = _vibes[index];
              final isSelected = widget.selectedVibe == vibe.label;

              return AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  final pulse = sin(_pulseController.value * pi + index * 0.8) * 0.5 + 0.5;

                  return GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      widget.onVibeChanged(isSelected ? null : vibe.label);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOutBack,
                      margin: const EdgeInsets.only(right: 12),
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        gradient: isSelected
                            ? LinearGradient(colors: vibe.colors)
                            : null,
                        color: isSelected ? null : Colors.white.withValues(alpha: 0.05),
                        border: Border.all(
                          color: isSelected
                              ? Colors.white.withValues(alpha: 0.3)
                              : Color.lerp(vibe.colors[0], vibe.colors[1], 0.5)!
                                  .withValues(alpha: 0.15 + pulse * 0.15),
                          width: isSelected ? 1.5 : 1,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: vibe.colors[0].withValues(alpha: 0.4),
                                  blurRadius: 20,
                                  spreadRadius: 1,
                                ),
                              ]
                            : [
                                BoxShadow(
                                  color: vibe.colors[0].withValues(alpha: pulse * 0.08),
                                  blurRadius: 12,
                                ),
                              ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            vibe.icon,
                            color: isSelected
                                ? Colors.white
                                : Color.lerp(vibe.colors[0], vibe.colors[1], 0.5)!
                                    .withValues(alpha: 0.7),
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            vibe.label,
                            style: GoogleFonts.poppins(
                              color: isSelected
                                  ? Colors.white
                                  : Colors.white.withValues(alpha: 0.5),
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                    ),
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

class _VibeData {
  final String label;
  final IconData icon;
  final List<Color> colors;

  const _VibeData(this.label, this.icon, this.colors);
}
