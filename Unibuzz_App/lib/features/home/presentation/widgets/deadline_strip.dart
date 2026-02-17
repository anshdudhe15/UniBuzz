import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../../events/models/event_model.dart';
import '../../../events/services/event_service.dart';
import '../../../events/presentation/pages/event_detail_page.dart';

/// Upcoming deadlines with draining progress bars creating urgency.
class DeadlineStrip extends StatefulWidget {
  const DeadlineStrip({super.key});

  @override
  State<DeadlineStrip> createState() => _DeadlineStripState();
}

class _DeadlineStripState extends State<DeadlineStrip> {
  final EventService _eventService = EventService();
  List<EventModel> _events = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    try {
      final events = await _eventService.getUpcomingEvents(limit: 3);
      if (mounted) {
        setState(() {
          _events = events;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const SizedBox(
        height: 200,
        child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }
    if (_events.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Icon(Icons.timer_rounded, size: 18, color: AppColors.warning),
              const SizedBox(width: 6),
              Text(
                'DEADLINES APPROACHING',
                style: GoogleFonts.racingSansOne(
                  color: Colors.white,
                  fontSize: 18,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...List.generate(_events.length, (i) {
            final event = _events[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _DeadlineCard(event: event, index: i)
                  .animate(delay: (100 * i).ms)
                  .fadeIn(duration: 400.ms)
                  .slideX(begin: -0.05, end: 0, curve: Curves.easeOut),
            );
          }),
        ],
      ),
    );
  }
}

class _DeadlineCard extends StatelessWidget {
  final EventModel event;
  final int index;
  const _DeadlineCard({required this.event, required this.index});

  _Urgency _getUrgency(int idx) {
    if (idx == 0) return _Urgency.high;
    if (idx == 1) return _Urgency.medium;
    return _Urgency.low;
  }

  IconData _getIconFromType(String? type) {
    if (type == null) return Icons.event_rounded;
    final t = type.toLowerCase();
    if (t.contains('hackathon')) return Icons.code_rounded;
    if (t.contains('cultural')) return Icons.theater_comedy_rounded;
    if (t.contains('sport')) return Icons.sports_basketball_rounded;
    if (t.contains('gaming')) return Icons.videogame_asset_rounded;
    if (t.contains('workshop')) return Icons.smart_toy_rounded;
    return Icons.event_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final urgency = _getUrgency(index);
    final Color urgencyColor = switch (urgency) {
      _Urgency.high => AppColors.error,
      _Urgency.medium => AppColors.warning,
      _Urgency.low => AppColors.accent,
    };

    // Calculate progress based on days remaining
    DateTime? eventDate;
    try {
      if (event.roundsJson != null && event.roundsJson!.isNotEmpty) {
        eventDate = DateTime.parse(event.roundsJson![0]['start']);
      } else if (event.createdAt != null) {
        eventDate = event.createdAt;
      }
    } catch (e) {
      eventDate = null;
    }
    
    final daysLeft = eventDate != null ? eventDate.difference(DateTime.now()).inDays : 15;
    final progress = (daysLeft > 0 && daysLeft <= 30) ? (daysLeft / 30).clamp(0.0, 1.0) : 0.5;

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => EventDetailPage(event: event)),
        );
      },
      child: GlassContainer(
        borderRadius: BorderRadius.circular(14),
        blur: 10,
        opacity: 0.05,
        padding: const EdgeInsets.all(14),
        border: Border.all(color: urgencyColor.withValues(alpha: 0.15)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: urgencyColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(_getIconFromType(event.eventType), color: urgencyColor, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Register Now',
                        style: TextStyle(
                          color: urgencyColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    HapticFeedback.mediumImpact();
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => EventDetailPage(event: event)),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: urgencyColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: urgencyColor.withValues(alpha: 0.25)),
                    ),
                    child: Text(
                      'Register →',
                      style: TextStyle(
                        color: urgencyColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            // Progress bar
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Stack(
                children: [
                  Container(
                    height: 4,
                    width: double.infinity,
                    color: Colors.white.withValues(alpha: 0.06),
                  ),
                  FractionallySizedBox(
                    widthFactor: progress,
                    child: Container(
                      height: 4,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        gradient: LinearGradient(
                          colors: [
                            urgencyColor.withValues(alpha: 0.6),
                            urgencyColor,
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: urgencyColor.withValues(alpha: 0.5),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                    ),
                  )
                      .animate(onPlay: (c) => c.repeat(reverse: true))
                      .shimmer(
                        color: Colors.white.withValues(alpha: 0.3),
                        duration: 2000.ms,
                      ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _Urgency { high, medium, low }
