import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';

import '../../../../core/widgets/particle_field.dart';

import '../widgets/home_header.dart';
import '../widgets/hero_category_section.dart';
import '../widgets/live_activity_feed.dart';
import '../widgets/stats_banner.dart';
import '../widgets/trending_events.dart';
import '../widgets/deadline_strip.dart';
import '../widgets/leaderboard_peek.dart';
import '../widgets/buzz_feed.dart';
import '../widgets/hero_banner.dart';

import '../../../discover/presentation/pages/discover_page.dart';
import '../../../search/presentation/pages/search_page.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import '../../../mentor/presentation/pages/mentor_page.dart';
import '../../../events/presentation/pages/hackathons_page.dart';
import '../../../events/presentation/pages/cultural_page.dart';
import '../../../events/presentation/pages/sports_page.dart';
import '../../../events/presentation/pages/gaming_page.dart';
import '../../../events/presentation/pages/workshops_page.dart';
import '../../../events/presentation/pages/clubs_page.dart';
import '../../../events/presentation/pages/fests_page.dart';
import '../../../../core/widgets/page_transitions.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  int _currentIndex = 0;
  late final AnimationController _navGlowController;

  @override
  void initState() {
    super.initState();
    _navGlowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _navGlowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.background,
        extendBody: true,
        body: Stack(
          children: [
            // ── Ambient glow orbs ──
            Positioned(
              top: -100,
              right: -80,
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: 90, sigmaY: 90),
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary.withValues(alpha: 0.13),
                  ),
                ),
              ),
            )
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .scaleXY(begin: 1.0, end: 1.25, duration: 5.seconds, curve: Curves.easeInOut)
                .moveY(begin: 0, end: 30, duration: 6.seconds, curve: Curves.easeInOut),

            Positioned(
              bottom: 80,
              left: -60,
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: 70, sigmaY: 70),
                child: Container(
                  width: 240,
                  height: 240,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.accent.withValues(alpha: 0.04),
                  ),
                ),
              ),
            )
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .scaleXY(begin: 1.0, end: 1.3, duration: 7.seconds, curve: Curves.easeInOut)
                .moveX(begin: 0, end: 40, duration: 8.seconds, curve: Curves.easeInOut),

            // ── Floating particles ──
            Positioned.fill(
              child: IgnorePointer(
                child: ParticleField(
                  particleCount: 12,
                  color: AppColors.primary.withValues(alpha: 0.4),
                  maxSize: 2.5,
                  minSize: 1.0,
                ),
              ),
            ),

            // ── Screen content ──
            IndexedStack(
              index: _currentIndex,
              children: [
                _HomeContent(
                  onSwitchToSearch: () => setState(() => _currentIndex = 2),
                ),
                const DiscoverPage(),
                const SearchPage(),
                const ProfilePage(),
              ],
            ),
          ],
        ),
        bottomNavigationBar: _buildGlassDockNav(),
      ),
    );
  }

  /// Neon-lit floating dock navigation bar with black background.
  Widget _buildGlassDockNav() {
    // Map each index to its neon color
    const neonColors = [
      AppColors.neonCyan,    // Home
      AppColors.neonPurple,  // Discover
      AppColors.accent,      // Search
      AppColors.neonPink,    // Vibe-Check
    ];
    final activeColor = neonColors[_currentIndex];

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 8),
      child: AnimatedBuilder(
        animation: _navGlowController,
        builder: (context, child) {
          final glowPulse = 0.12 + (_navGlowController.value * 0.10);
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            height: 68,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(36),
              color: const Color(0xFF050508),
              border: Border.all(
                color: activeColor.withValues(alpha: 0.15 + _navGlowController.value * 0.08),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: activeColor.withValues(alpha: glowPulse),
                  blurRadius: 35,
                  spreadRadius: 1,
                  offset: const Offset(0, 2),
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.7),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildNavItem(Icons.home_rounded, 'Home', 0, neonColors[0]),
                _buildNavItem(Icons.explore_rounded, 'Discover', 1, neonColors[1]),
                _buildNavItem(Icons.search_rounded, 'Search', 2, neonColors[2]),
                _buildNavItem(Icons.person_rounded, 'Vibe-Check', 3, neonColors[3]),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index, Color neonColor) {
    final bool isSelected = _currentIndex == index;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _currentIndex = index);
      },
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 64,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutCubic,
                padding: EdgeInsets.all(isSelected ? 9 : 7),
                decoration: BoxDecoration(
                  color: isSelected
                      ? neonColor.withValues(alpha: 0.12)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: neonColor.withValues(alpha: 0.4),
                            blurRadius: 18,
                            spreadRadius: 2,
                          ),
                          BoxShadow(
                            color: neonColor.withValues(alpha: 0.2),
                            blurRadius: 30,
                            spreadRadius: 4,
                          ),
                        ]
                      : [],
                ),
                child: AnimatedScale(
                  scale: isSelected ? 1.15 : 1.0,
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutBack,
                  child: Icon(
                    icon,
                    color: isSelected ? neonColor : Colors.white24,
                    size: 22,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 200),
                  style: TextStyle(
                    color: isSelected ? neonColor : Colors.transparent,
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                    shadows: isSelected
                        ? [
                            Shadow(
                              color: neonColor.withValues(alpha: 0.5),
                              blurRadius: 8,
                            ),
                          ]
                        : [],
                  ),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.fade,
                    softWrap: false,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeContent extends StatefulWidget {
  final VoidCallback? onSwitchToSearch;

  const _HomeContent({this.onSwitchToSearch});

  @override
  State<_HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<_HomeContent> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await Future.delayed(const Duration(milliseconds: 300));
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        const HomeHeader(),
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── 1. Full-Width Hero Event Slider (website-style with fade transitions) ──
              HeroBanner(onSwitchToSearch: widget.onSwitchToSearch),

              const SizedBox(height: 24),

              // ── 2. Explore Campus Vibes (3D Carousel) ──
              HeroCategorySection(
                onCategoryTap: (category) {
                  Widget? page;
                  switch (category) {
                    case 'Hackathons':
                      page = const HackathonsPage();
                      break;
                    case 'Cultural':
                      page = const CulturalPage();
                      break;
                    case 'Sports':
                      page = const SportsPage();
                      break;
                    case 'Gaming':
                      page = const GamingPage();
                      break;
                    case 'Sessions':
                      page = const WorkshopsPage();
                      break;
                    case 'Mentors':
                      page = const MentorPage();
                      break;
                    case 'Clubs':
                      page = const ClubsPage();
                      break;
                    case 'Fests':
                      page = const FestsPage();
                      break;
                  }
                  if (page != null) {
                    Navigator.push(context, SlideUpRoute(page: page));
                  }
                },
                onCategoryLongPress: (category) {},
              ),

              const SizedBox(height: 28),

              // ── 4. "What's Buzzing" Greeting ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getGreeting(),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.6),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [AppColors.white, AppColors.accent],
                      ).createShader(bounds),
                      child: Text(
                        "WHAT'S BUZZING?",
                        style: GoogleFonts.racingSansOne(
                          fontSize: 28,
                          color: Colors.white,
                          letterSpacing: 1.5,
                          shadows: [
                            Shadow(
                              color: AppColors.primary.withValues(alpha: 0.5),
                              blurRadius: 16,
                            ),
                          ],
                        ),
                      ),
                    )
                        .animate()
                        .fadeIn(duration: 600.ms)
                        .slideX(begin: -0.05, end: 0)
                        .shimmer(
                          color: AppColors.accent.withValues(alpha: 0.15),
                          duration: 2500.ms,
                          delay: 800.ms,
                        ),
                  ],
                ),
              )
                  .animate()
                  .fadeIn(duration: 500.ms)
                  .slideY(begin: 0.06, end: 0),

              const SizedBox(height: 24),

              // ── 5. Happening Now — Live Activity Feed ──
              const LiveActivityFeed()
                  .animate()
                  .fadeIn(duration: 500.ms, delay: 200.ms)
                  .slideY(begin: 0.06, end: 0),

              const SizedBox(height: 28),

              // ── 5. Stats Banner — "Your Skills. Verified On Chain." ──
              const StatsBanner()
                  .animate()
                  .fadeIn(duration: 600.ms, delay: 250.ms)
                  .slideY(begin: 0.06, end: 0),

              const SizedBox(height: 28),

              // ── 6. Trending Events ──
              const TrendingEvents()
                  .animate()
                  .fadeIn(duration: 500.ms, delay: 300.ms)
                  .slideY(begin: 0.06, end: 0),

              const SizedBox(height: 28),

              // ── 8. Deadlines Approaching ──
              const DeadlineStrip()
                  .animate()
                  .fadeIn(duration: 500.ms, delay: 350.ms)
                  .slideY(begin: 0.06, end: 0),

              const SizedBox(height: 28),

              // ── 9. Leaderboard Peek ──
              const LeaderboardPeek()
                  .animate()
                  .fadeIn(duration: 500.ms, delay: 400.ms)
                  .slideY(begin: 0.06, end: 0),

              const SizedBox(height: 28),

              // ── 10. Buzz Feed — Community Moments ──
              const BuzzFeed()
                  .animate()
                  .fadeIn(duration: 500.ms, delay: 450.ms)
                  .slideY(begin: 0.06, end: 0),

              const SizedBox(height: 120),
            ],
          ),
        ),
      ],
    );
  }

  static String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 5) return 'Late Night Grind?';
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    if (hour < 21) return 'Good Evening';
    return 'Night Owl Mode';
  }


}
