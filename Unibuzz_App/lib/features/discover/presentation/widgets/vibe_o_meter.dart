import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/constants/app_colors.dart';

/// VIBE-O-METER — A live activity tracker with animated donut chart
/// Shows user's campus engagement based on events attended, sessions joined, etc.
class VibeOMeter extends StatefulWidget {
  final int eventsAttended;
  final int sessionsJoined;
  final int clubsParticipated;
  final int certificatesEarned;
  final VoidCallback? onTap;

  const VibeOMeter({
    super.key,
    this.eventsAttended = 0,
    this.sessionsJoined = 0,
    this.clubsParticipated = 0,
    this.certificatesEarned = 0,
    this.onTap,
  });

  @override
  State<VibeOMeter> createState() => _VibeOMeterState();
}

class _VibeOMeterState extends State<VibeOMeter> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    
    _progressAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
    );
    
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  int get _totalActivities =>
      widget.eventsAttended + widget.sessionsJoined + widget.clubsParticipated + widget.certificatesEarned;

  double get _vibeScore {
    // Calculate vibe score out of 100
    final events = (widget.eventsAttended * 2.5).clamp(0, 25);
    final sessions = (widget.sessionsJoined * 2.0).clamp(0, 20);
    final clubs = (widget.clubsParticipated * 3.0).clamp(0, 30);
    final certs = (widget.certificatesEarned * 5.0).clamp(0, 25);
    return (events + sessions + clubs + certs).clamp(0, 100).toDouble();
  }

  String get _vibeLevel {
    final score = _vibeScore;
    if (score >= 80) return 'LEGENDARY';
    if (score >= 60) return 'FIRE';
    if (score >= 40) return 'RISING';
    if (score >= 20) return 'WARMING UP';
    return 'NEWBIE';
  }

  Color get _vibeColor {
    final score = _vibeScore;
    if (score >= 80) return const Color(0xFFFFD700); // Gold
    if (score >= 60) return AppColors.neonPink;
    if (score >= 40) return AppColors.accent;
    if (score >= 20) return AppColors.neonCyan;
    return Colors.grey;
  }

  List<_DonutSegment> get _segments {
    final total = _totalActivities.toDouble();
    if (total == 0) {
      return [
        _DonutSegment(1.0, Colors.grey.withValues(alpha: 0.2), 'No Activity'),
      ];
    }

    return [
      if (widget.eventsAttended > 0)
        _DonutSegment(
          widget.eventsAttended / total,
          AppColors.neonPink,
          'Events',
        ),
      if (widget.sessionsJoined > 0)
        _DonutSegment(
          widget.sessionsJoined / total,
          AppColors.neonCyan,
          'Sessions',
        ),
      if (widget.clubsParticipated > 0)
        _DonutSegment(
          widget.clubsParticipated / total,
          AppColors.accent,
          'Clubs',
        ),
      if (widget.certificatesEarned > 0)
        _DonutSegment(
          widget.certificatesEarned / total,
          const Color(0xFFFFD700),
          'Certificates',
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.only(left: 22, right: 22, bottom: 14),
          child: Row(
            children: [
              Text(
                'VIBE-O-METER',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.35),
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.8,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: _vibeColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: _vibeColor.withValues(alpha: 0.3)),
                ),
                child: Text(
                  _vibeLevel,
                  style: TextStyle(
                    color: _vibeColor,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '${_vibeScore.toInt()}%',
                style: TextStyle(
                  color: _vibeColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  shadows: [
                    Shadow(
                      color: _vibeColor.withValues(alpha: 0.5),
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Main Donut Chart Card
        GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact();
            widget.onTap?.call();
          },
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 22),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.05),
                  Colors.white.withValues(alpha: 0.02),
                ],
              ),
              border: Border.all(
                color: _vibeColor.withValues(alpha: 0.2),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: _vibeColor.withValues(alpha: 0.1),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Column(
              children: [
                // Donut Chart
                AnimatedBuilder(
                  animation: _progressAnimation,
                  builder: (context, child) {
                    return SizedBox(
                      width: 180,
                      height: 180,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Donut chart
                          CustomPaint(
                            size: const Size(180, 180),
                            painter: _DonutChartPainter(
                              segments: _segments,
                              progress: _progressAnimation.value,
                            ),
                          ),
                          // Center content
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.local_fire_department_rounded,
                                color: _vibeColor,
                                size: 40,
                                shadows: [
                                  Shadow(
                                    color: _vibeColor.withValues(alpha: 0.8),
                                    blurRadius: 16,
                                  ),
                                ],
                              )
                              .animate(onPlay: (c) => c.repeat(reverse: true))
                              .scaleXY(begin: 1.0, end: 1.15, duration: 1.5.seconds),
                              const SizedBox(height: 8),
                              Text(
                                '${(_vibeScore * _progressAnimation.value).toInt()}',
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 36,
                                  fontWeight: FontWeight.w900,
                                  height: 1.0,
                                  shadows: [
                                    Shadow(
                                      color: _vibeColor.withValues(alpha: 0.6),
                                      blurRadius: 12,
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                'VIBE SCORE',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.5),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),

                const SizedBox(height: 24),

                // Stats breakdown
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: [
                    if (widget.eventsAttended > 0)
                      _StatChip(
                        label: 'Events',
                        value: widget.eventsAttended,
                        color: AppColors.neonPink,
                        icon: Icons.celebration,
                      ),
                    if (widget.sessionsJoined > 0)
                      _StatChip(
                        label: 'Sessions',
                        value: widget.sessionsJoined,
                        color: AppColors.neonCyan,
                        icon: Icons.school,
                      ),
                    if (widget.clubsParticipated > 0)
                      _StatChip(
                        label: 'Clubs',
                        value: widget.clubsParticipated,
                        color: AppColors.accent,
                        icon: Icons.groups,
                      ),
                    if (widget.certificatesEarned > 0)
                      _StatChip(
                        label: 'Certificates',
                        value: widget.certificatesEarned,
                        color: const Color(0xFFFFD700),
                        icon: Icons.workspace_premium,
                      ),
                  ],
                ),

                if (_totalActivities == 0) ...[
                  const SizedBox(height: 16),
                  Text(
                    '🚀 Start attending events to boost your vibe!',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.4),
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  final IconData icon;

  const _StatChip({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 6),
          Text(
            '$value',
            style: TextStyle(
              color: color,
              fontSize: 14,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.6),
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _DonutSegment {
  final double percentage;
  final Color color;
  final String label;

  _DonutSegment(this.percentage, this.color, this.label);
}

class _DonutChartPainter extends CustomPainter {
  final List<_DonutSegment> segments;
  final double progress;

  _DonutChartPainter({required this.segments, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const strokeWidth = 24.0;

    // Background ring
    final bgPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius - strokeWidth / 2, bgPaint);

    // Draw segments
    double startAngle = -pi / 2; // Start at top
    for (final segment in segments) {
      final sweepAngle = 2 * pi * segment.percentage * progress;

      final segmentPaint = Paint()
        ..color = segment.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..shader = RadialGradient(
          colors: [
            segment.color,
            segment.color.withValues(alpha: 0.6),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius));

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - strokeWidth / 2),
        startAngle,
        sweepAngle,
        false,
        segmentPaint,
      );

      // Glow effect
      final glowPaint = Paint()
        ..color = segment.color.withValues(alpha: 0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth + 4
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - strokeWidth / 2),
        startAngle,
        sweepAngle,
        false,
        glowPaint,
      );

      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
