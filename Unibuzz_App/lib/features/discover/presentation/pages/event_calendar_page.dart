import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/page_transitions.dart';
import '../../../../core/widgets/particle_field.dart';
import '../../../events/models/event_model.dart';
import '../../../events/presentation/pages/event_detail_page.dart';

/// A full calendar page showing events on each day.
/// Users can also add personal events (stored locally).
class EventCalendarPage extends StatefulWidget {
  final List<EventModel> events;

  const EventCalendarPage({super.key, required this.events});

  @override
  State<EventCalendarPage> createState() => _EventCalendarPageState();
}

class _EventCalendarPageState extends State<EventCalendarPage> {
  late DateTime _focusedMonth;
  DateTime? _selectedDay;
  List<Map<String, dynamic>> _personalEvents = [];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _focusedMonth = DateTime(now.year, now.month);
    _selectedDay = DateTime(now.year, now.month, now.day);
    _loadPersonalEvents();
  }

  // ── Persistence ──
  Future<void> _loadPersonalEvents() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('personal_events');
    if (raw != null) {
      setState(() {
        _personalEvents = List<Map<String, dynamic>>.from(json.decode(raw));
      });
    }
  }

  Future<void> _savePersonalEvents() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('personal_events', json.encode(_personalEvents));
  }

  // ── Helpers ──
  List<EventModel> _eventsForDay(DateTime day) {
    return widget.events.where((e) {
      // Check rounds_json first for actual event dates
      if (e.roundsJson != null && e.roundsJson!.isNotEmpty) {
        try {
          for (final round in e.roundsJson!) {
            final start = DateTime.parse(round['start']);
            if (start.year == day.year && start.month == day.month && start.day == day.day) {
              return true;
            }
          }
        } catch (_) {}
      }
      // Fallback to createdAt
      if (e.createdAt != null) {
        return e.createdAt!.year == day.year &&
            e.createdAt!.month == day.month &&
            e.createdAt!.day == day.day;
      }
      return false;
    }).toList();
  }

  List<Map<String, dynamic>> _personalEventsForDay(DateTime day) {
    return _personalEvents.where((pe) {
      final d = DateTime.parse(pe['date']);
      return d.year == day.year && d.month == day.month && d.day == day.day;
    }).toList();
  }

  bool _dayHasEvents(DateTime day) {
    return _eventsForDay(day).isNotEmpty || _personalEventsForDay(day).isNotEmpty;
  }

  int _daysInMonth(DateTime month) {
    return DateTime(month.year, month.month + 1, 0).day;
  }

  int _firstWeekdayOfMonth(DateTime month) {
    return DateTime(month.year, month.month, 1).weekday % 7; // 0 = Sun
  }

  void _prevMonth() {
    setState(() {
      _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month - 1);
      _selectedDay = null;
    });
  }

  void _nextMonth() {
    setState(() {
      _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1);
      _selectedDay = null;
    });
  }

  void _showAddEventSheet() {
    final nameController = TextEditingController();
    String selectedType = 'Assignment';
    DateTime selectedDate = _selectedDay ?? DateTime.now();
    TimeOfDay selectedTime = TimeOfDay.now();
    final types = ['Assignment', 'Exam', 'Submission', 'Personal', 'Meeting', 'Other'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Container(
              margin: const EdgeInsets.all(16),
              padding: EdgeInsets.only(
                top: 24,
                left: 24,
                right: 24,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                color: AppColors.surfaceLight,
                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                boxShadow: [
                  BoxShadow(color: AppColors.primary.withValues(alpha: 0.15), blurRadius: 30),
                ],
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      children: [
                        ShaderMask(
                          shaderCallback: (b) => const LinearGradient(
                            colors: [AppColors.accent, AppColors.neonCyan],
                          ).createShader(b),
                          child: Text(
                            'ADD EVENT',
                            style: GoogleFonts.racingSansOne(color: Colors.white, fontSize: 22, letterSpacing: 1.2),
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () => Navigator.pop(ctx),
                          child: Icon(Icons.close_rounded, color: Colors.white.withValues(alpha: 0.4), size: 22),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // Event Name
                    _sheetLabel('EVENT NAME'),
                    const SizedBox(height: 6),
                    _sheetTextField(nameController, 'e.g. Data Structures Assignment'),
                    const SizedBox(height: 16),
                    // Event Type
                    _sheetLabel('TYPE'),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: types.map((t) {
                        final isSel = selectedType == t;
                        return GestureDetector(
                          onTap: () => setSheetState(() => selectedType = t),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              color: isSel ? AppColors.primary.withValues(alpha: 0.25) : Colors.white.withValues(alpha: 0.04),
                              border: Border.all(
                                color: isSel ? AppColors.primary.withValues(alpha: 0.5) : Colors.white.withValues(alpha: 0.08),
                              ),
                            ),
                            child: Text(
                              t,
                              style: TextStyle(
                                color: isSel ? AppColors.primary : Colors.white.withValues(alpha: 0.5),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    // Date
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _sheetLabel('DATE'),
                              const SizedBox(height: 6),
                              GestureDetector(
                                onTap: () async {
                                  final picked = await showDatePicker(
                                    context: ctx,
                                    initialDate: selectedDate,
                                    firstDate: DateTime.now().subtract(const Duration(days: 30)),
                                    lastDate: DateTime.now().add(const Duration(days: 365)),
                                    builder: (c, child) => Theme(
                                      data: ThemeData.dark().copyWith(
                                        colorScheme: const ColorScheme.dark(primary: AppColors.primary),
                                      ),
                                      child: child!,
                                    ),
                                  );
                                  if (picked != null) setSheetState(() => selectedDate = picked);
                                },
                                child: _sheetValueBox(
                                  DateFormat('MMM d, yyyy').format(selectedDate),
                                  Icons.calendar_today_rounded,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _sheetLabel('TIME'),
                              const SizedBox(height: 6),
                              GestureDetector(
                                onTap: () async {
                                  final picked = await showTimePicker(
                                    context: ctx,
                                    initialTime: selectedTime,
                                    builder: (c, child) => Theme(
                                      data: ThemeData.dark().copyWith(
                                        colorScheme: const ColorScheme.dark(primary: AppColors.primary),
                                      ),
                                      child: child!,
                                    ),
                                  );
                                  if (picked != null) setSheetState(() => selectedTime = picked);
                                },
                                child: _sheetValueBox(
                                  selectedTime.format(ctx),
                                  Icons.access_time_rounded,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Day label (auto-filled)
                    Text(
                      DateFormat('EEEE').format(selectedDate),
                      style: TextStyle(color: AppColors.neonCyan.withValues(alpha: 0.4), fontSize: 11, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 20),
                    // ADD TO CALENDAR button
                    GestureDetector(
                      onTap: () {
                        if (nameController.text.trim().isEmpty) return;
                        HapticFeedback.mediumImpact();
                        final newEvent = {
                          'name': nameController.text.trim(),
                          'type': selectedType,
                          'date': DateTime(
                            selectedDate.year, selectedDate.month, selectedDate.day,
                            selectedTime.hour, selectedTime.minute,
                          ).toIso8601String(),
                        };
                        setState(() => _personalEvents.add(newEvent));
                        _savePersonalEvents();
                        Navigator.pop(ctx);
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: const LinearGradient(
                            colors: [AppColors.accent, AppColors.neonCyan],
                          ),
                          boxShadow: [
                            BoxShadow(color: AppColors.accent.withValues(alpha: 0.3), blurRadius: 16),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.add_rounded, color: Colors.black, size: 18),
                            const SizedBox(width: 8),
                            Text(
                              'ADD TO CALENDAR',
                              style: GoogleFonts.poppins(
                                color: Colors.black,
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _sheetLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        color: Colors.white.withValues(alpha: 0.3),
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _sheetTextField(TextEditingController ctrl, String hint) {
    return TextField(
      controller: ctrl,
      style: GoogleFonts.poppins(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.poppins(color: Colors.white.withValues(alpha: 0.2), fontSize: 14),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.04),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.primary.withValues(alpha: 0.5)),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }

  Widget _sheetValueBox(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: Colors.white.withValues(alpha: 0.04),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 14),
          const SizedBox(width: 8),
          Text(text, style: TextStyle(color: Colors.white, fontSize: 13)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Ambient
          Positioned(
            top: -50, right: -40,
            child: Container(
              width: 180, height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [AppColors.primary.withValues(alpha: 0.12), Colors.transparent]),
              ),
            ),
          ),
          Positioned(
            bottom: 100, left: -60,
            child: Container(
              width: 160, height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [AppColors.neonCyan.withValues(alpha: 0.06), Colors.transparent]),
              ),
            ),
          ),
          const Positioned.fill(
            child: IgnorePointer(child: ParticleField(particleCount: 10, color: Colors.white, maxSize: 1)),
          ),
          SafeArea(
            child: Column(
              children: [
                // ── Top bar ──
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.06),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                          ),
                          child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 16),
                        ),
                      ),
                      const SizedBox(width: 14),
                      ShaderMask(
                        shaderCallback: (b) => const LinearGradient(
                          colors: [AppColors.accent, AppColors.neonCyan],
                        ).createShader(b),
                        child: Text(
                          'CALENDAR',
                          style: GoogleFonts.racingSansOne(color: Colors.white, fontSize: 22, letterSpacing: 1.2),
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: _showAddEventSheet,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            gradient: LinearGradient(
                              colors: [AppColors.accent.withValues(alpha: 0.2), AppColors.accent.withValues(alpha: 0.08)],
                            ),
                            border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.add_rounded, color: AppColors.accent, size: 14),
                              const SizedBox(width: 4),
                              Text('ADD', style: TextStyle(color: AppColors.accent, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.6)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ).animate().fade(duration: 400.ms),

                // ── Month nav ──
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: _prevMonth,
                        child: Icon(Icons.chevron_left_rounded, color: Colors.white.withValues(alpha: 0.5), size: 28),
                      ),
                      Text(
                        DateFormat('MMMM yyyy').format(_focusedMonth),
                        style: GoogleFonts.poppins(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                      GestureDetector(
                        onTap: _nextMonth,
                        child: Icon(Icons.chevron_right_rounded, color: Colors.white.withValues(alpha: 0.5), size: 28),
                      ),
                    ],
                  ),
                ),

                // ── Weekday headers ──
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    children: ['SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT']
                        .map((d) => Expanded(
                              child: Center(
                                child: Text(
                                  d,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.25),
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                              ),
                            ))
                        .toList(),
                  ),
                ),
                const SizedBox(height: 6),

                // ── Calendar grid ──
                _buildCalendarGrid(today),

                const SizedBox(height: 12),

                // ── Events for selected day ──
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: _selectedDay == null
                        ? Center(
                            key: const ValueKey('no_sel'),
                            child: Text(
                              'Tap a day to see events',
                              style: TextStyle(color: Colors.white.withValues(alpha: 0.25), fontSize: 13),
                            ),
                          )
                        : _buildSelectedDayEvents(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarGrid(DateTime today) {
    final daysInMonth = _daysInMonth(_focusedMonth);
    final firstWeekday = _firstWeekdayOfMonth(_focusedMonth);
    final totalCells = firstWeekday + daysInMonth;
    final rows = ((totalCells) / 7).ceil();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Column(
        children: List.generate(rows, (row) {
          return Row(
            children: List.generate(7, (col) {
              final index = row * 7 + col;
              if (index < firstWeekday || index >= firstWeekday + daysInMonth) {
                return const Expanded(child: SizedBox(height: 42));
              }
              final day = DateTime(_focusedMonth.year, _focusedMonth.month, index - firstWeekday + 1);
              final isToday = day == today;
              final isSelected = _selectedDay != null && day == _selectedDay;
              final hasEvents = _dayHasEvents(day);

              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedDay = day);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: 42,
                    margin: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: isSelected
                          ? AppColors.primary.withValues(alpha: 0.3)
                          : isToday
                              ? AppColors.neonCyan.withValues(alpha: 0.08)
                              : Colors.transparent,
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary.withValues(alpha: 0.5)
                            : isToday
                                ? AppColors.neonCyan.withValues(alpha: 0.2)
                                : Colors.transparent,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${day.day}',
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : isToday
                                    ? AppColors.neonCyan
                                    : Colors.white.withValues(alpha: 0.55),
                            fontSize: 13,
                            fontWeight: isSelected || isToday ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                        if (hasEvents)
                          Container(
                            margin: const EdgeInsets.only(top: 2),
                            width: 4,
                            height: 4,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected ? AppColors.accent : AppColors.neonPink,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          );
        }),
      ),
    );
  }

  Widget _buildSelectedDayEvents() {
    final events = _eventsForDay(_selectedDay!);
    final personal = _personalEventsForDay(_selectedDay!);

    if (events.isEmpty && personal.isEmpty) {
      return Padding(
        key: ValueKey('empty_$_selectedDay'),
        padding: const EdgeInsets.symmetric(horizontal: 22),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_available_rounded, color: Colors.white.withValues(alpha: 0.1), size: 40),
            const SizedBox(height: 10),
            Text(
              'No events on ${DateFormat('MMM d').format(_selectedDay!)}',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontSize: 13),
            ),
            const SizedBox(height: 6),
            GestureDetector(
              onTap: _showAddEventSheet,
              child: Text(
                'Tap + to add one',
                style: TextStyle(color: AppColors.accent.withValues(alpha: 0.5), fontSize: 11, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      );
    }

    return ListView(
      key: ValueKey('events_$_selectedDay'),
      padding: const EdgeInsets.symmetric(horizontal: 22),
      children: [
        // Supabase events
        ...events.map((event) => GestureDetector(
              onTap: () => Navigator.push(context, SlideUpRoute(page: EventDetailPage(event: event))),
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
                      width: 44, height: 44,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        image: DecorationImage(image: NetworkImage(event.imageUrl), fit: BoxFit.cover),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(event.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 2),
                          Text('${event.category} • ${event.time}',
                              style: TextStyle(color: AppColors.neonCyan.withValues(alpha: 0.5), fontSize: 10, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                    Icon(Icons.arrow_forward_ios_rounded, color: Colors.white.withValues(alpha: 0.15), size: 14),
                  ],
                ),
              ),
            )),
        // Personal events
        ...personal.map((pe) {
          final dt = DateTime.parse(pe['date']);
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.accent.withValues(alpha: 0.1)),
            ),
            child: Row(
              children: [
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: AppColors.accent.withValues(alpha: 0.1),
                  ),
                  child: Icon(_typeIcon(pe['type']), color: AppColors.accent, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(pe['name'] ?? 'Event', maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text('${pe['type']} • ${DateFormat('h:mm a').format(dt)}',
                          style: TextStyle(color: AppColors.accent.withValues(alpha: 0.5), fontSize: 10, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    color: AppColors.accent.withValues(alpha: 0.1),
                  ),
                  child: Text('PERSONAL', style: TextStyle(color: AppColors.accent, fontSize: 7, fontWeight: FontWeight.w800, letterSpacing: 0.6)),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  IconData _typeIcon(String? type) {
    switch (type) {
      case 'Assignment': return Icons.assignment_rounded;
      case 'Exam': return Icons.quiz_rounded;
      case 'Submission': return Icons.upload_file_rounded;
      case 'Meeting': return Icons.groups_rounded;
      case 'Personal': return Icons.person_rounded;
      default: return Icons.event_rounded;
    }
  }
}
