import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../events/models/event_model.dart';

/// A sonar-style radar visualization that plots events
/// based on time proximity: center = today, outer ring = this month.
class EventRadar extends StatefulWidget {
  final List<EventModel> events;
  final ValueChanged<EventModel>? onEventTap;

  const EventRadar({
    super.key,
    required this.events,
    this.onEventTap,
  });

  @override
  State<EventRadar> createState() => _EventRadarState();
}

class _EventRadarState extends State<EventRadar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scanController;

  @override
  void initState() {
    super.initState();
    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    )..repeat();
  }

  @override
  void dispose() {
    _scanController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 22, bottom: 14),
          child: Row(
            children: [
              Text(
                'EVENT RADAR',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.35),
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.8,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.neonCyan,
                  boxShadow: [BoxShadow(color: AppColors.neonCyan, blurRadius: 6)],
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 280,
          child: AnimatedBuilder(
            animation: _scanController,
            builder: (context, _) {
              return CustomPaint(
                painter: _RadarPainter(
                  scanAngle: _scanController.value * 2 * pi,
                  events: widget.events,
                ),
                child: _buildEventDots(),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEventDots() {
    if (widget.events.isEmpty) {
      return Center(
        child: Text(
          'No events\non radar',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white.withValues(alpha: 0.25), fontSize: 11),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final centerX = constraints.maxWidth / 2;
        final centerY = constraints.maxHeight / 2;
        final maxRadius = min(centerX, centerY) - 20;
        final rng = Random(42); // deterministic positions

        return Stack(
          children: [
            // Center count
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${widget.events.length}',
                    style: GoogleFonts.racingSansOne(
                      color: AppColors.neonCyan,
                      fontSize: 28,
                    ),
                  ),
                  Text(
                    'EVENTS',
                    style: TextStyle(
                      color: AppColors.neonCyan.withValues(alpha: 0.5),
                      fontSize: 8,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            // Event dots
            ...List.generate(min(widget.events.length, 12), (i) {
              final event = widget.events[i];
              final angle = (i / min(widget.events.length, 12)) * 2 * pi + rng.nextDouble() * 0.5;
              final distanceFactor = 0.3 + rng.nextDouble() * 0.6; // Spread across rings
              final radius = maxRadius * distanceFactor;
              final dotSize = 6.0 + (event.participantsCount / 10).clamp(0, 10).toDouble();

              final x = centerX + cos(angle) * radius - dotSize / 2;
              final y = centerY + sin(angle) * radius - dotSize / 2;

              // Highlight based on scan line proximity
              final scanAngle = _scanController.value * 2 * pi;
              final angleDiff = (angle - scanAngle).abs() % (2 * pi);
              final isNearScan = angleDiff < 0.5 || angleDiff > 2 * pi - 0.5;

              return Positioned(
                left: x,
                top: y,
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    widget.onEventTap?.call(event);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: dotSize,
                    height: dotSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isNearScan
                          ? AppColors.neonCyan
                          : AppColors.neonCyan.withValues(alpha: 0.4),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.neonCyan.withValues(alpha: isNearScan ? 0.6 : 0.15),
                          blurRadius: isNearScan ? 12 : 4,
                          spreadRadius: isNearScan ? 2 : 0,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }
}

class _RadarPainter extends CustomPainter {
  final double scanAngle;
  final List<EventModel> events;

  _RadarPainter({required this.scanAngle, required this.events});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = min(center.dx, center.dy) - 10;

    // Draw concentric rings
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    for (int i = 1; i <= 3; i++) {
      final r = maxRadius * (i / 3);
      ringPaint.color = AppColors.neonCyan.withValues(alpha: 0.08 + i * 0.02);
      canvas.drawCircle(center, r, ringPaint);
    }

    // Draw cross-hairs
    final crossPaint = Paint()
      ..color = AppColors.neonCyan.withValues(alpha: 0.06)
      ..strokeWidth = 0.5;
    canvas.drawLine(
      Offset(center.dx, center.dy - maxRadius),
      Offset(center.dx, center.dy + maxRadius),
      crossPaint,
    );
    canvas.drawLine(
      Offset(center.dx - maxRadius, center.dy),
      Offset(center.dx + maxRadius, center.dy),
      crossPaint,
    );

    // Draw scan line with gradient trail
    final scanPaint = Paint()
      ..shader = SweepGradient(
        center: Alignment.center,
        startAngle: scanAngle - 0.8,
        endAngle: scanAngle,
        colors: [
          AppColors.neonCyan.withValues(alpha: 0.0),
          AppColors.neonCyan.withValues(alpha: 0.15),
        ],
        transform: GradientRotation(0),
      ).createShader(Rect.fromCircle(center: center, radius: maxRadius))
      ..style = PaintingStyle.fill;

    // Draw the sweep arc
    final sweepPath = Path()
      ..moveTo(center.dx, center.dy)
      ..arcTo(
        Rect.fromCircle(center: center, radius: maxRadius),
        scanAngle - 0.8,
        0.8,
        false,
      )
      ..close();
    canvas.drawPath(sweepPath, scanPaint);

    // Draw the scan line itself
    final linePaint = Paint()
      ..color = AppColors.neonCyan.withValues(alpha: 0.4)
      ..strokeWidth = 1.5;
    canvas.drawLine(
      center,
      Offset(
        center.dx + cos(scanAngle) * maxRadius,
        center.dy + sin(scanAngle) * maxRadius,
      ),
      linePaint,
    );

    // Center dot
    canvas.drawCircle(
      center,
      3,
      Paint()..color = AppColors.neonCyan.withValues(alpha: 0.6),
    );
  }

  @override
  bool shouldRepaint(_RadarPainter oldDelegate) =>
      oldDelegate.scanAngle != scanAngle;
}
