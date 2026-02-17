import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../events/models/event_model.dart';

/// "YOUR ODDS" — events scored by the user's chance of success.
/// Each card has a speedometer-style animated gauge showing the chance %.
class ChanceFactor extends StatelessWidget {
  final List<EventModel> events;
  final List<String> userInterests; // e.g. ['hackathon', 'gaming']
  final String? userDepartment;     // e.g. 'CSE'
  final ValueChanged<EventModel>? onEventTap;

  const ChanceFactor({
    super.key,
    required this.events,
    this.userInterests = const [],
    this.userDepartment,
    this.onEventTap,
  });

  /// Calculate a "chance" score 0..100 based on:
  /// - Low participant count → fewer competitors
  /// - Department match
  /// - Interest match
  double _chanceScore(EventModel event) {
    double score = 50; // base

    // Fewer participants = higher chance
    final p = event.participantsCount;
    if (p < 5) {
      score += 30;
    } else if (p < 15) {
      score += 20;
    } else if (p < 30) {
      score += 10;
    } else if (p > 80) {
      score -= 10;
    }

    // Department match
    if (userDepartment != null &&
        (event.department.toLowerCase().contains(userDepartment!.toLowerCase()) ||
         event.category.toLowerCase().contains(userDepartment!.toLowerCase()))) {
      score += 12;
    }

    // Interest match
    final type = event.eventType?.toLowerCase() ?? '';
    final cat = event.category.toLowerCase();
    for (final interest in userInterests) {
      if (type.contains(interest.toLowerCase()) || cat.contains(interest.toLowerCase())) {
        score += 10;
        break;
      }
    }

    // Solo events have less competition than team events by nature
    if (!event.isTeamEvent) {
      score += 5;
    }

    return score.clamp(5, 98);
  }

  @override
  Widget build(BuildContext context) {
    // Score and sort
    final scored = events.map((e) => _ScoredEvent(e, _chanceScore(e))).toList()
      ..sort((a, b) => b.score.compareTo(a.score));

    final top = scored.take(8).toList();

    if (top.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 22, right: 22, bottom: 14),
          child: Row(
            children: [
              Text(
                'YOUR ODDS',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.35),
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.8,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '— PLAY SMART',
                style: TextStyle(
                  color: AppColors.accent.withValues(alpha: 0.35),
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 210,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            physics: const BouncingScrollPhysics(),
            itemCount: top.length,
            itemBuilder: (context, index) {
              return _ChanceCard(
                scored: top[index],
                onTap: () {
                  HapticFeedback.lightImpact();
                  onEventTap?.call(top[index].event);
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ScoredEvent {
  final EventModel event;
  final double score;
  const _ScoredEvent(this.event, this.score);
}

class _ChanceCard extends StatefulWidget {
  final _ScoredEvent scored;
  final VoidCallback onTap;

  const _ChanceCard({required this.scored, required this.onTap});

  @override
  State<_ChanceCard> createState() => _ChanceCardState();
}

class _ChanceCardState extends State<_ChanceCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _gaugeController;
  late final Animation<double> _gaugeAnimation;

  @override
  void initState() {
    super.initState();
    _gaugeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _gaugeAnimation = Tween<double>(begin: 0, end: widget.scored.score / 100)
        .animate(CurvedAnimation(parent: _gaugeController, curve: Curves.easeOutCubic));

    // Stagger start for visual effect
    Future.delayed(Duration(milliseconds: 200 + Random().nextInt(400)), () {
      if (mounted) _gaugeController.forward();
    });
  }

  @override
  void dispose() {
    _gaugeController.dispose();
    super.dispose();
  }

  Color get _gaugeColor {
    final score = widget.scored.score;
    if (score >= 70) return const Color(0xFF00E676);
    if (score >= 40) return const Color(0xFFFFD600);
    return const Color(0xFFFF5252);
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.scored.event;
    final color = _gaugeColor;

    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        width: 160,
        margin: const EdgeInsets.only(right: 14),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: Colors.white.withValues(alpha: 0.04),
          border: Border.all(color: color.withValues(alpha: 0.15)),
          boxShadow: [
            BoxShadow(color: color.withValues(alpha: 0.06), blurRadius: 16),
          ],
        ),
        child: Column(
          children: [
            // Gauge
            SizedBox(
              width: 80,
              height: 80,
              child: AnimatedBuilder(
                animation: _gaugeAnimation,
                builder: (context, _) {
                  return CustomPaint(
                    painter: _GaugePainter(
                      progress: _gaugeAnimation.value,
                      color: color,
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${(widget.scored.score).toInt()}%',
                            style: GoogleFonts.racingSansOne(
                              color: color,
                              fontSize: 20,
                            ),
                          ),
                          Text(
                            'CHANCE',
                            style: TextStyle(
                              color: color.withValues(alpha: 0.5),
                              fontSize: 7,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            // Event name
            Text(
              event.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 6),
            // Category + participants
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    event.category,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.35),
                      fontSize: 8,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text('•', style: TextStyle(color: Colors.white.withValues(alpha: 0.2), fontSize: 8)),
                ),
                Text(
                  '${event.participantsCount}',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.35), fontSize: 8, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const Spacer(),
            // GO FOR IT button
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: LinearGradient(
                  colors: [color.withValues(alpha: 0.2), color.withValues(alpha: 0.08)],
                ),
                border: Border.all(color: color.withValues(alpha: 0.25)),
              ),
              child: Text(
                'GO FOR IT',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: color,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double progress; // 0..1
  final Color color;

  _GaugePainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 6;
    const startAngle = 2.4; // 135° in radians
    const sweepAngle = 4.0; // 230° arc

    // Background track
    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..color = color.withValues(alpha: 0.1);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      trackPaint,
    );

    // Filled arc
    final fillPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        startAngle: startAngle,
        endAngle: startAngle + sweepAngle,
        colors: [
          color.withValues(alpha: 0.5),
          color,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle * progress,
      false,
      fillPaint,
    );

    // Glow dot at the tip
    if (progress > 0.01) {
      final tipAngle = startAngle + sweepAngle * progress;
      final tipX = center.dx + cos(tipAngle) * radius;
      final tipY = center.dy + sin(tipAngle) * radius;
      canvas.drawCircle(
        Offset(tipX, tipY),
        4,
        Paint()..color = color.withValues(alpha: 0.6),
      );
      canvas.drawCircle(
        Offset(tipX, tipY),
        8,
        Paint()..color = color.withValues(alpha: 0.15),
      );
    }
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.progress != progress || old.color != color;
}
