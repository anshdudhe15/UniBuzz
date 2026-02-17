import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import 'package:unibuzz/features/events/models/event_model.dart';
import 'package:unibuzz/features/events/services/event_service.dart';
import '../../../events/presentation/pages/event_detail_page.dart';
import '../../../events/presentation/pages/create_team_page.dart';
import '../../../events/presentation/pages/solo_registration_page.dart';

/// Immersive website-style hero event slider.
/// Full-bleed background images, bold italic taglines, skewed CTA buttons,
/// auto-sliding every 5 seconds with neon slide indicators.
class HeroBanner extends StatefulWidget {
  final VoidCallback? onSwitchToSearch;

  const HeroBanner({super.key, this.onSwitchToSearch});

  @override
  State<HeroBanner> createState() => _HeroBannerState();
}

class _HeroBannerState extends State<HeroBanner> {
  final PageController _controller = PageController();
  int _current = 0;
  Timer? _autoScroll;
  final EventService _eventService = EventService();
  List<EventModel> _events = [];
  bool _isLoading = true;

  /// Unique Gen-Z captions — each slide gets a different vibe (indexed).
  static const _uniqueCaptions = <List<String>>[
    ["WE DON'T JUST ATTEND.", 'WE TAKE OVER.'],
    ['ZERO CHILL.', 'ALL THRILL.'],
    ['BUILT DIFFERENT.', 'PROVE IT HERE.'],
    ['STOP SCROLLING.', 'START SHOWING UP.'],
    ['NO CAP.', 'PURE TALENT.'],
    ['YOUR ERA.', 'OWN IT NOW.'],
    ['MAIN CHARACTER', 'ENERGY ONLY.'],
    ['SLAY THE STAGE.', 'FLEX THE SKILLS.'],
    ['GO ALL IN.', 'CAMPUS TAKES OVER.'],
    ['SKIP THE BORING.', 'JOIN THE ICONIC.'],
  ];

  static const List<Color> _accentColors = [
    AppColors.accent,
    AppColors.neonCyan,
    AppColors.neonPink,
    AppColors.neonPurple,
    AppColors.accent,
    AppColors.neonCyan,
    AppColors.neonPink,
    AppColors.neonPurple,
    AppColors.accent,
    AppColors.neonCyan,
  ];

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final next = _controller.page?.round() ?? 0;
      if (_current != next && mounted) setState(() => _current = next);
    });
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    try {
      final events = await _eventService.getUpcomingEvents(limit: 10);
      if (!mounted) return;
      setState(() {
        _events = events;
        _isLoading = false;
      });
      if (_events.isNotEmpty) _startAutoScroll();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  void _startAutoScroll() {
    _autoScroll = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || !_controller.hasClients || _events.isEmpty) return;
      final next = (_current + 1) % _events.length;
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _autoScroll?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const SizedBox(
        height: 380,
        child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }
    if (_events.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 380,
      width: double.infinity,
      child: Stack(
        children: [
          // ── Event Slides with Fade Transitions ──
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 800),
            switchInCurve: Curves.easeIn,
            switchOutCurve: Curves.easeOut,
            transitionBuilder: (Widget child, Animation<double> animation) {
              return FadeTransition(
                opacity: animation,
                child: child,
              );
            },
            child: _HeroSlide(
              key: ValueKey<int>(_current),
              event: _events[_current],
              accentColor: _accentColors[_current % _accentColors.length],
              tagline: _uniqueCaptions[_current % _uniqueCaptions.length][0],
              subtitle: _uniqueCaptions[_current % _uniqueCaptions.length][1],
              onSwitchToSearch: widget.onSwitchToSearch,
            ),
          ),

          // ── Invisible PageView for swipe gestures ──
          Positioned.fill(
            child: PageView.builder(
              controller: _controller,
              itemCount: _events.length,
              physics: const BouncingScrollPhysics(),
              itemBuilder: (context, index) => const SizedBox.shrink(),
            ),
          ),

          // ── Scrolling Marquee (subtle background text) ──
          Positioned.fill(
            child: IgnorePointer(
              child: Center(
                child: Transform.rotate(
                  angle: -0.10,
                  child: _MarqueeText(),
                ),
              ),
            ),
          ),

          // ── Bottom Slide Indicators ──
          Positioned(
            bottom: 14,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_events.length, (i) {
                final active = i == _current;
                return GestureDetector(
                  onTap: () => _controller.animateToPage(i,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOut),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: active ? 28 : 6,
                    height: 4,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      color: active
                          ? AppColors.accent
                          : Colors.white.withValues(alpha: 0.25),
                      boxShadow: active
                          ? [
                              BoxShadow(
                                color: AppColors.accent.withValues(alpha: 0.6),
                                blurRadius: 8,
                              ),
                            ]
                          : [],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

/// A single immersive hero slide.
class _HeroSlide extends StatelessWidget {
  final EventModel event;
  final Color accentColor;
  final String tagline;
  final String subtitle;
  final VoidCallback? onSwitchToSearch;

  const _HeroSlide({
    super.key,
    required this.event,
    required this.accentColor,
    required this.tagline,
    required this.subtitle,
    this.onSwitchToSearch,
  });

  @override
  Widget build(BuildContext context) {
    final String timeLeft = event.timeLeft;
    final bool isLive = timeLeft.toUpperCase().contains('LIVE') ||
        timeLeft.toUpperCase().contains('NOW');

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => EventDetailPage(event: event)),
        );
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          // ── Background Image ──
          Image.network(
            event.imageUrl,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              color: const Color(0xFF0A0A0F),
              child: const Center(
                child: Icon(Icons.broken_image, color: Colors.white24, size: 48),
              ),
            ),
          ),

          // ── Dark Gradient Overlay ──
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.15),
                  Colors.black.withValues(alpha: 0.45),
                  Colors.black.withValues(alpha: 0.92),
                ],
                stops: const [0.0, 0.35, 1.0],
              ),
            ),
          ),

          // ── Left Accent Bar ──
          Positioned(
            left: 0,
            top: 60,
            bottom: 60,
            child: Container(
              width: 4,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    accentColor.withValues(alpha: 0.0),
                    accentColor,
                    accentColor.withValues(alpha: 0.0),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: accentColor.withValues(alpha: 0.6),
                    blurRadius: 10,
                  ),
                ],
              ),
            ),
          ),

          // ── Content ──
          Positioned(
            left: 24,
            right: 24,
            bottom: 38,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Tag badges row
                Row(
                  children: [
                    // Category pill with glass effect
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            color: Colors.white.withValues(alpha: 0.08),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.auto_awesome, size: 11, color: accentColor),
                              const SizedBox(width: 6),
                              Text(
                                event.category.toUpperCase(),
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Live or countdown badge
                    if (isLive)
                      _LiveDot()
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: accentColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: accentColor.withValues(alpha: 0.3)),
                        ),
                        child: Text(
                          timeLeft.toUpperCase(),
                          style: TextStyle(
                            color: accentColor,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),

                // Big bold tagline (line 1)
                Text(
                  tagline,
                  style: GoogleFonts.racingSansOne(
                    fontSize: 36,
                    color: Colors.white,
                    height: 0.88,
                    letterSpacing: -0.5,
                  ),
                ),
                // Gradient subtitle (line 2)
                ShaderMask(
                  shaderCallback: (bounds) => LinearGradient(
                    colors: [Colors.white, Colors.white.withValues(alpha: 0.4)],
                  ).createShader(bounds),
                  child: Text(
                    subtitle,
                    style: GoogleFonts.racingSansOne(
                      fontSize: 36,
                      color: Colors.white,
                      height: 0.88,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                // Event name
                Text(
                  event.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: accentColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 14),

                // CTA Buttons (skewed, website-style)
                Row(
                  children: [
                    // "JOIN THE HYPE" — solid skewed button → event registration
                    GestureDetector(
                      onTap: () {
                        HapticFeedback.mediumImpact();
                        if (event.isTeamEvent) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => CreateTeamPage(event: event)),
                          );
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    SoloRegistrationPage(event: event)),
                          );
                        }
                      },
                      child: Transform(
                        transform: Matrix4.skewX(-0.15),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 18, vertical: 10),
                          decoration: BoxDecoration(
                            color: AppColors.accent,
                            borderRadius: BorderRadius.circular(3),
                            boxShadow: [
                              const BoxShadow(
                                color: AppColors.primary,
                                offset: Offset(4, 4),
                              ),
                              BoxShadow(
                                color: AppColors.accent.withValues(alpha: 0.3),
                                blurRadius: 16,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Transform(
                            transform: Matrix4.skewX(0.15),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'JOIN THE HYPE',
                                  style: GoogleFonts.poppins(
                                    color: Colors.black,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(Icons.bolt_rounded,
                                    size: 14, color: Colors.black),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    // "VIEW" — outlined glass skewed button → search events
                    GestureDetector(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        if (onSwitchToSearch != null) {
                          onSwitchToSearch!();
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    EventDetailPage(event: event)),
                          );
                        }
                      },
                      child: Transform(
                        transform: Matrix4.skewX(-0.15),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(3),
                                border: Border.all(
                                    color:
                                        Colors.white.withValues(alpha: 0.2)),
                                color: Colors.white.withValues(alpha: 0.05),
                              ),
                              child: Transform(
                                transform: Matrix4.skewX(0.15),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'VIEW',
                                      style: GoogleFonts.poppins(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 1,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    const Icon(Icons.arrow_forward_rounded,
                                        size: 13, color: Colors.white70),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Pulsing red LIVE badge.
class _LiveDot extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: AppColors.error,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                    color: AppColors.error.withValues(alpha: 0.8),
                    blurRadius: 6),
              ],
            ),
          )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scaleXY(begin: 1.0, end: 1.5, duration: 800.ms),
          const SizedBox(width: 5),
          const Text(
            'LIVE',
            style: TextStyle(
              color: Colors.white,
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }
}

/// Scrolling background marquee — giant semi-transparent text.
class _MarqueeText extends StatefulWidget {
  @override
  State<_MarqueeText> createState() => _MarqueeTextState();
}

class _MarqueeTextState extends State<_MarqueeText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const marquee = '  NO_FOMO  REAL_IMPACT  LEVEL_UP  GO_BIG  '
        '  NO_FOMO  REAL_IMPACT  LEVEL_UP  GO_BIG  ';

    return ClipRect(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(-_ctrl.value * 1800, 0),
            child: child,
          );
        },
        child: Text(
          marquee,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.visible,
          style: GoogleFonts.racingSansOne(
            fontSize: 80,
            color: Colors.white.withValues(alpha: 0.025),
            height: 1.0,
          ),
        ),
      ),
    );
  }
}