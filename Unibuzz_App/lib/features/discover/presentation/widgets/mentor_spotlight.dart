import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../mentor/models/mentor_model.dart';

/// Auto-rotating mentor spotlight with a neon-ringed photo
/// and a one-liner quote / specialization. Cycles every 6 seconds.
class MentorSpotlight extends StatefulWidget {
  final List<MentorModel> mentors;
  final ValueChanged<MentorModel>? onMentorTap;

  const MentorSpotlight({
    super.key,
    required this.mentors,
    this.onMentorTap,
  });

  @override
  State<MentorSpotlight> createState() => _MentorSpotlightState();
}

class _MentorSpotlightState extends State<MentorSpotlight>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  Timer? _autoTimer;
  late final AnimationController _ringController;

  @override
  void initState() {
    super.initState();
    _ringController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    )..repeat();

    if (widget.mentors.length > 1) {
      _autoTimer = Timer.periodic(const Duration(seconds: 6), (_) {
        if (mounted) {
          setState(() {
            _currentIndex = (_currentIndex + 1) % widget.mentors.length;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    _ringController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.mentors.isEmpty) return const SizedBox.shrink();

    final mentor = widget.mentors[_currentIndex];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 22, bottom: 14),
          child: Text(
            'MENTOR SPOTLIGHT',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.35),
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.8,
            ),
          ),
        ),
        GestureDetector(
          onTap: () => widget.onMentorTap?.call(mentor),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 700),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween(
                    begin: const Offset(0, 0.05),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: _MentorCard(
              key: ValueKey(mentor.mentorId),
              mentor: mentor,
              ringAnimation: _ringController,
            ),
          ),
        ),
        // Dots indicator
        if (widget.mentors.length > 1)
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                widget.mentors.length.clamp(0, 5),
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == _currentIndex ? 18 : 5,
                  height: 5,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(3),
                    color: i == _currentIndex
                        ? AppColors.primary
                        : Colors.white.withValues(alpha: 0.12),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _MentorCard extends StatelessWidget {
  final MentorModel mentor;
  final AnimationController ringAnimation;

  const _MentorCard({
    super.key,
    required this.mentor,
    required this.ringAnimation,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 22),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: Colors.white.withValues(alpha: 0.04),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
            blurRadius: 20,
          ),
        ],
      ),
      child: Row(
        children: [
          // Neon-ring photo
          AnimatedBuilder(
            animation: ringAnimation,
            builder: (context, child) {
              return Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: SweepGradient(
                    startAngle: ringAnimation.value * 6.28,
                    colors: [
                      AppColors.primary,
                      AppColors.neonCyan,
                      AppColors.neonPink,
                      AppColors.primary,
                    ],
                  ),
                ),
                padding: const EdgeInsets.all(2.5),
                child: child,
              );
            },
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.background,
              ),
              padding: const EdgeInsets.all(2),
              child: ClipOval(
                child: Image.network(
                  mentor.safeImageUrl,
                  width: 62,
                  height: 62,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 62,
                    height: 62,
                    color: AppColors.surfaceLight,
                    child: Icon(
                      Icons.person_rounded,
                      color: Colors.white.withValues(alpha: 0.3),
                      size: 28,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        mentor.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (mentor.verified)
                      Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: Icon(
                          Icons.verified_rounded,
                          color: AppColors.neonCyan,
                          size: 14,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  mentor.specialization ?? 'Mentor',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.primary.withValues(alpha: 0.7),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  (mentor.about ?? '').isNotEmpty
                      ? '"${mentor.about}"'
                      : '${mentor.department ?? 'Faculty'} • ${mentor.yearsExperience}y exp',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.4),
                    fontSize: 11,
                    fontStyle: (mentor.about ?? '').isNotEmpty ? FontStyle.italic : FontStyle.normal,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          // Arrow
          Icon(
            Icons.arrow_forward_ios_rounded,
            color: Colors.white.withValues(alpha: 0.15),
            size: 14,
          ),
        ],
      ),
    );
  }
}
