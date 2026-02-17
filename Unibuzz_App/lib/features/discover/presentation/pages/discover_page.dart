import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/page_transitions.dart';
import '../../../../core/widgets/particle_field.dart';
import '../../../events/models/event_model.dart';
import '../../../events/presentation/pages/event_detail_page.dart';
import '../../../events/services/event_service.dart';
import '../../../mentor/models/mentor_model.dart';
import '../../../mentor/services/mentor_service.dart';
import '../widgets/morphing_search_bar.dart';
import '../widgets/vibe_selector.dart';
import '../widgets/vibe_match_cards.dart';
import '../widgets/event_radar.dart';
import '../widgets/trending_tags.dart';
import '../widgets/week_timeline.dart';
import '../widgets/vibe_o_meter.dart';
import '../widgets/mentor_spotlight.dart';

class DiscoverPage extends StatefulWidget {
  const DiscoverPage({super.key});

  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  final EventService _eventService = EventService();
  final MentorService _mentorService = MentorService();

  List<EventModel> _allEvents = [];
  List<MentorModel> _mentors = [];
  bool _isLoading = true;
  String? _selectedVibe;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final results = await Future.wait([
        _eventService.getAllEvents(),
        _mentorService.getAllMentors(),
      ]);
      if (mounted) {
        setState(() {
          _allEvents = results[0] as List<EventModel>;
          _mentors = results[1] as List<MentorModel>;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading discover data: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Returns events filtered by the current vibe and search query.
  List<EventModel> get _filteredEvents {
    var events = List<EventModel>.from(_allEvents);

    // Vibe filter → map vibes to event types
    if (_selectedVibe != null) {
      final vibeMap = {
        'COMPETE': ['hackathon', 'gaming', 'sports', 'competition'],
        'CREATE': ['cultural', 'workshop', 'design', 'art'],
        'LEARN': ['workshop', 'seminar', 'webinar', 'lecture'],
        'CONNECT': ['networking', 'meetup', 'social', 'club'],
        'CHILL': ['cultural', 'music', 'fun', 'casual'],
      };
      final matchTypes = vibeMap[_selectedVibe] ?? [];
      events = events.where((e) {
        final type = e.eventType?.toLowerCase() ?? '';
        final cats = e.category.toLowerCase();
        return matchTypes.any((t) => type.contains(t) || cats.contains(t));
      }).toList();
    }

    // Search filter
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      events = events.where((e) {
        return e.name.toLowerCase().contains(q) ||
            (e.description?.toLowerCase().contains(q) ?? false) ||
            e.category.toLowerCase().contains(q);
      }).toList();
    }

    return events;
  }

  void _navigateToEvent(EventModel event) {
    Navigator.push(context, SlideUpRoute(page: EventDetailPage(event: event)));
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    final filtered = _filteredEvents;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // ── Ambient glow orbs ──
          Positioned(
            top: -60,
            left: -40,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.primary.withValues(alpha: 0.15),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 60,
            right: -50,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.neonCyan.withValues(alpha: 0.06),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: MediaQuery.of(context).size.height * 0.4,
            left: -80,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.neonPink.withValues(alpha: 0.05),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          // Subtle particles
          const Positioned.fill(
            child: IgnorePointer(
              child: ParticleField(particleCount: 14, color: Colors.white, maxSize: 1.2),
            ),
          ),
          // ── Main scrollable content ──
          SafeArea(
            bottom: false,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // ── Header ──
                SliverToBoxAdapter(
                  child: ClipRRect(
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.white.withValues(alpha: 0.03),
                              Colors.transparent,
                            ],
                          ),
                        ),
                        child: Row(
                          children: [
                            ShaderMask(
                              shaderCallback: (bounds) => const LinearGradient(
                                colors: [AppColors.accent, AppColors.primary],
                              ).createShader(bounds),
                              child: Text(
                                'DISCOVER',
                                style: GoogleFonts.racingSansOne(
                                  color: Colors.white,
                                  fontSize: 26,
                                  letterSpacing: 1.6,
                                ),
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.primary.withValues(alpha: 0.3),
                                ),
                              ),
                              child: Text(
                                '${filtered.length} EVENTS',
                                style: TextStyle(
                                  color: AppColors.primary.withValues(alpha: 0.9),
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ).animate().fade(duration: 500.ms).slideY(begin: -0.1, end: 0),
                ),

                // ── 1. Morphing Search Bar ──
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 20),
                    child: MorphingSearchBar(
                      onSearch: (q) => setState(() => _searchQuery = q),
                    ),
                  ).animate().fade(duration: 500.ms, delay: 100.ms),
                ),

                // ── 2. Vibe Selector ──
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 22),
                    child: VibeSelector(
                      selectedVibe: _selectedVibe,
                      onVibeChanged: (v) => setState(() => _selectedVibe = v),
                    ),
                  ).animate().fade(duration: 500.ms, delay: 200.ms),
                ),

                // ── 3. Vibe Match Cards (Swipe Deck) ──
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 28),
                    child: RepaintBoundary(
                      child: VibeMatchCards(events: filtered),
                    ),
                  ).animate().fade(duration: 600.ms, delay: 300.ms),
                ),

                // ── 4. Event Radar ──
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 28),
                    child: RepaintBoundary(
                      child: EventRadar(
                        events: filtered,
                        onEventTap: _navigateToEvent,
                      ),
                    ),
                  ).animate().fade(duration: 600.ms, delay: 400.ms),
                ),

                // ── 5. Trending Tags / Buzz Map ──
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 28),
                    child: RepaintBoundary(
                      child: TrendingTags(
                        onTagTap: (tag) {
                          setState(() => _searchQuery = tag.replaceAll('#', ''));
                        },
                      ),
                    ),
                  ).animate().fade(duration: 600.ms, delay: 500.ms),
                ),

                // ── 6. This Week Timeline ──
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 28),
                    child: WeekTimeline(
                      events: _allEvents,
                      onEventTap: _navigateToEvent,
                    ),
                  ).animate().fade(duration: 600.ms, delay: 600.ms),
                ),

                // ── 7. Vibe-O-Meter (Your Engagement Tracker) ──
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 28),
                    child: const VibeOMeter(
                      eventsAttended: 8,
                      sessionsJoined: 5,
                      clubsParticipated: 2,
                      certificatesEarned: 3,
                    ),
                  ).animate().fade(duration: 600.ms, delay: 700.ms),
                ),

                // ── 8. Mentor Spotlight ──
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 100),
                    child: MentorSpotlight(mentors: _mentors),
                  ).animate().fade(duration: 600.ms, delay: 800.ms),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
