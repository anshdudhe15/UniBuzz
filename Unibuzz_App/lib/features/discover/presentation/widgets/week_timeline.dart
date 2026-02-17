import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/page_transitions.dart';
import '../../../events/models/event_model.dart';
import '../pages/event_calendar_page.dart';

/// Horizontal 7-day timeline. "Today" card glows neon.
/// Tap a day to see that day's events in an expandable list.
class WeekTimeline extends StatefulWidget {
  final List<EventModel> events;
  final ValueChanged<EventModel>? onEventTap;

  const WeekTimeline({
    super.key,
    required this.events,
    this.onEventTap,
  });

  @override
  State<WeekTimeline> createState() => _WeekTimelineState();
}

class _WeekTimelineState extends State<WeekTimeline> {
  int _selectedDayIndex = 0; // 0 = today

  late final List<DateTime> _days;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _days = List.generate(7, (i) => DateTime(now.year, now.month, now.day + i));
  }

  List<EventModel> _eventsForDay(DateTime day) {
    return widget.events.where((e) {
      if (e.createdAt == null) return false;
      final eventDate = e.createdAt!;
      return eventDate.year == day.year &&
          eventDate.month == day.month &&
          eventDate.day == day.day;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 22, right: 22, bottom: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'THIS WEEK',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.35),
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.8,
                ),
              ),
              GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  Navigator.push(
                    context,
                    SlideUpRoute(
                      page: EventCalendarPage(events: widget.events),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: AppColors.neonCyan.withValues(alpha: 0.08),
                    border: Border.all(color: AppColors.neonCyan.withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.calendar_month_rounded, color: AppColors.neonCyan, size: 12),
                      const SizedBox(width: 4),
                      Text(
                        'VIEW CALENDAR',
                        style: TextStyle(
                          color: AppColors.neonCyan,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        // Day pills
        SizedBox(
          height: 72,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            physics: const BouncingScrollPhysics(),
            itemCount: 7,
            itemBuilder: (context, i) => _DayPill(
              date: _days[i],
              isToday: i == 0,
              isSelected: _selectedDayIndex == i,
              eventCount: _eventsForDay(_days[i]).length,
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _selectedDayIndex = i);
              },
            ),
          ),
        ),
        const SizedBox(height: 14),
        // Events for selected day
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _buildDayEvents(),
        ),
      ],
    );
  }

  Widget _buildDayEvents() {
    final dayEvents = _eventsForDay(_days[_selectedDayIndex]);

    if (dayEvents.isEmpty) {
      return Padding(
        key: ValueKey('empty_$_selectedDayIndex'),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
          ),
          child: Row(
            children: [
              Icon(Icons.event_available_rounded, color: Colors.white.withValues(alpha: 0.15), size: 28),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  _selectedDayIndex == 0
                      ? 'Nothing today — time to chill 🍃'
                      : 'No events on ${DateFormat('EEE, MMM d').format(_days[_selectedDayIndex])}',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.3),
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      key: ValueKey('events_$_selectedDayIndex'),
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: Column(
        children: dayEvents.take(4).map((event) {
          return GestureDetector(
            onTap: () => widget.onEventTap?.call(event),
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      image: DecorationImage(
                        image: NetworkImage(event.imageUrl),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          event.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          event.category,
                          style: TextStyle(
                            color: AppColors.neonCyan.withValues(alpha: 0.6),
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${event.participantsCount}',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _DayPill extends StatelessWidget {
  final DateTime date;
  final bool isToday;
  final bool isSelected;
  final int eventCount;
  final VoidCallback onTap;

  const _DayPill({
    required this.date,
    required this.isToday,
    required this.isSelected,
    required this.eventCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dayName = isToday ? 'TODAY' : DateFormat('EEE').format(date).toUpperCase();
    final dayNum = DateFormat('d').format(date);
    final isActive = isSelected;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutBack,
        margin: const EdgeInsets.only(right: 10),
        width: 54,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: isActive
              ? LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.primary.withValues(alpha: 0.6),
                    AppColors.primary.withValues(alpha: 0.2),
                  ],
                )
              : null,
          color: isActive ? null : Colors.white.withValues(alpha: 0.04),
          border: Border.all(
            color: isActive
                ? AppColors.primary.withValues(alpha: 0.5)
                : isToday
                    ? AppColors.neonCyan.withValues(alpha: 0.2)
                    : Colors.white.withValues(alpha: 0.06),
            width: isActive ? 1.5 : 1,
          ),
          boxShadow: isActive
              ? [BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 16)]
              : isToday
                  ? [BoxShadow(color: AppColors.neonCyan.withValues(alpha: 0.1), blurRadius: 10)]
                  : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              dayName,
              style: TextStyle(
                color: isActive
                    ? Colors.white
                    : isToday
                        ? AppColors.neonCyan
                        : Colors.white.withValues(alpha: 0.35),
                fontSize: 9,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              dayNum,
              style: GoogleFonts.racingSansOne(
                color: isActive
                    ? Colors.white
                    : Colors.white.withValues(alpha: 0.55),
                fontSize: 18,
              ),
            ),
            if (eventCount > 0)
              Container(
                margin: const EdgeInsets.only(top: 3),
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isActive ? AppColors.accent : AppColors.neonPink,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
