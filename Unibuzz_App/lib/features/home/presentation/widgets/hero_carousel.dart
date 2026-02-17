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

/// Full-width hero carousel with countdown timers, parallax, and LIVE indicators.
class HeroCarousel extends StatefulWidget {
  const HeroCarousel({super.key});

  @override
  State<HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends State<HeroCarousel> {
  final PageController _controller = PageController(viewportFraction: 0.92);
  int _current = 0;
  Timer? _autoScroll;

  final EventService _eventService = EventService();
  List<EventModel> _events = [];
  bool _isLoading = true;

  static const List<Color> _accentColors = [
    AppColors.neonCyan,
    AppColors.neonPink,
    AppColors.accent,
    AppColors.neonCyan,
    AppColors.neonPink,
  ];

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final next = _controller.page!.round();
      if (_current != next) setState(() => _current = next);
    });
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    try {
      final events = await _eventService.getUpcomingEvents(limit: 5);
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
      if (!mounted || !_controller.hasClients) return;
      final next = (_current + 1) % _events.length;
      _controller.animateToPage(next,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOutCubic);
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
        height: 260,
        child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }
    if (_events.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      children: [
        SizedBox(
          height: 240,
          child: PageView.builder(
            controller: _controller,
            itemCount: _events.length,
            physics: const BouncingScrollPhysics(),
            itemBuilder: (context, index) {
              final event = _events[index];
              final accentColor = _accentColors[index % _accentColors.length];
              return AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  double scale = 1.0;
                  double parallax = 0;
                  if (_controller.position.haveDimensions) {
                    final diff = _controller.page! - index;
                    scale = (1 - diff.abs() * 0.12).clamp(0.88, 1.0);
                    parallax = diff * -30;
                  }
                  return Center(
                    child: Transform.scale(
                      scale: scale,
                      child: _HeroCard(
                        event: event,
                        accentColor: accentColor,
                        isActive: index == _current,
                        parallaxOffset: parallax,
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        // Page indicator
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_events.length, (i) {
            final active = i == _current;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: active ? 24 : 6,
              height: 6,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: active ? AppColors.accent : Colors.white.withValues(alpha: 0.2),
                boxShadow: active
                    ? [BoxShadow(color: AppColors.accent.withValues(alpha: 0.5), blurRadius: 8)]
                    : [],
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  final EventModel event;
  final Color accentColor;
  final bool isActive;
  final double parallaxOffset;

  const _HeroCard({
    required this.event,
    required this.accentColor,
    required this.isActive,
    required this.parallaxOffset,
  });

  @override
  Widget build(BuildContext context) {
    final String timeLeft = event.timeLeft;
    final bool isLive = timeLeft.toUpperCase().contains('LIVE') || timeLeft.toUpperCase().contains('NOW');
    final String feeLabel = event.isPaid ? '₹${event.feeAmount.toStringAsFixed(0)}' : 'FREE';

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => EventDetailPage(event: event)),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: accentColor.withValues(alpha: 0.3),
                    blurRadius: 28,
                    offset: const Offset(0, 8),
                    spreadRadius: 2,
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.6),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Parallax background
              Transform.translate(
                offset: Offset(parallaxOffset, 0),
                child: Image.network(
                  event.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: AppColors.surfaceLight,
                    child: const Icon(Icons.broken_image, color: Colors.white24, size: 48),
                  ),
                ),
              ),
              // Gradient overlay
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.1),
                      Colors.black.withValues(alpha: 0.4),
                      Colors.black.withValues(alpha: 0.85),
                    ],
                    stops: const [0.0, 0.4, 1.0],
                  ),
                ),
              ),
              // Left accent bar
              Positioned(
                left: 0,
                top: 30,
                bottom: 30,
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
                        blurRadius: 8,
                      ),
                    ],
                  ),
                ),
              ),
              // Content
              Positioned(
                left: 20,
                right: 20,
                bottom: 18,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // LIVE badge or countdown
                    Row(
                      children: [
                        if (isLive)
                          _LiveBadge()
                        else
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: accentColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: accentColor.withValues(alpha: 0.4)),
                            ),
                            child: Text(
                              timeLeft.toUpperCase(),
                              style: TextStyle(
                                color: accentColor,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            event.category.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Bold italic title — website style
                    Text(
                      event.title.toUpperCase(),
                      style: GoogleFonts.racingSansOne(
                        fontSize: 32,
                        color: Colors.white,
                        height: 1.0,
                        letterSpacing: 1,
                        shadows: [
                          Shadow(
                            color: accentColor.withValues(alpha: 0.4),
                            blurRadius: 20,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      event.description ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Bottom row: stats + CTA
                    Row(
                      children: [
                        if (event.isPaid) ...[
                          Icon(Icons.emoji_events_rounded, size: 14, color: AppColors.accent),
                          const SizedBox(width: 4),
                          Text(feeLabel,
                              style: TextStyle(
                                  color: AppColors.accent,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700)),
                          const SizedBox(width: 16),
                        ],
                        Icon(Icons.people_alt_rounded, size: 14, color: Colors.white54),
                        const SizedBox(width: 4),
                        Text('${event.participantsCount}+',
                            style: const TextStyle(
                                color: Colors.white54,
                                fontSize: 12,
                                fontWeight: FontWeight.w600)),
                        const Spacer(),
                        // JOIN THE HYPE button
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.accent,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.accent.withValues(alpha: 0.4),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'JOIN',
                                style: GoogleFonts.poppins(
                                  color: Colors.black,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(Icons.bolt_rounded, size: 14, color: Colors.black),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LiveBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.5)),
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
                BoxShadow(color: AppColors.error.withValues(alpha: 0.8), blurRadius: 6),
              ],
            ),
          )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scaleXY(begin: 1.0, end: 1.6, duration: 800.ms),
          const SizedBox(width: 6),
          const Text(
            'LIVE NOW',
            style: TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
