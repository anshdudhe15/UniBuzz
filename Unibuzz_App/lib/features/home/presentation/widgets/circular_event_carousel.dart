import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../events/presentation/pages/event_detail_page.dart';
import '../../../../core/constants/app_colors.dart';
import 'package:unibuzz/features/events/models/event_model.dart';

class CircularEventCarousel extends StatefulWidget {
  const CircularEventCarousel({super.key});

  @override
  State<CircularEventCarousel> createState() => _CircularEventCarouselState();
}

class _CircularEventCarouselState extends State<CircularEventCarousel> {
  final PageController _pageController = PageController(viewportFraction: 0.5);
  int _currentPage = 0;

  // Placeholder events until connected to backend feed
  static final List<EventModel> _sampleEvents = [
    EventModel(
      eventId: 'sample-1',
      clubId: 'ai-society',
      name: 'Hackathon X 3.0',
      description: '48-hour build sprint across AI, Web3, and HealthTech.',
      eventType: 'technical',
      posterUrl: 'https://images.unsplash.com/photo-1517694712202-14dd9538aa97?w=800&q=80',
      isPaid: true,
      feeAmount: 200,
      minMembers: 2,
      maxMembers: 4,
      eventPlace: 'CS Block Lab 301',
      mode: 'offline',
      roundsCount: 2,
      roundsJson: const [
        {'start': '2026-02-17T09:00:00Z', 'end': '2026-02-17T21:00:00Z'},
      ],
    ),
    EventModel(
      eventId: 'sample-2',
      clubId: 'music-club',
      name: 'Neon Night',
      description: 'DJ night under neon lights with campus artists.',
      eventType: 'musical',
      posterUrl: 'https://images.unsplash.com/photo-1545128485-c400e7702796?w=800&q=80',
      isPaid: true,
      feeAmount: 149,
      minMembers: 1,
      maxMembers: 1,
      eventPlace: 'Open Air Theatre',
      mode: 'offline',
      roundsCount: 1,
      roundsJson: const [
        {'start': '2026-02-16T20:00:00Z', 'end': '2026-02-17T02:00:00Z'},
      ],
    ),
    EventModel(
      eventId: 'sample-3',
      clubId: 'robotics-club',
      name: 'RoboWars',
      description: 'Battle of bots in the main arena with multiple rounds.',
      eventType: 'technical',
      posterUrl: 'https://images.unsplash.com/photo-1485827404703-89b55fcc595e?w=800&q=80',
      isPaid: true,
      feeAmount: 300,
      minMembers: 2,
      maxMembers: 5,
      eventPlace: 'Main Arena',
      mode: 'offline',
      roundsCount: 3,
      roundsJson: const [
        {'start': '2026-02-20T10:00:00Z', 'end': '2026-02-20T12:00:00Z'},
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController.addListener(() {
      int next = _pageController.page!.round();
      if (_currentPage != next) {
        setState(() {
          _currentPage = next;
        });
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final events = _sampleEvents;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Row(
            children: [
              Text(
                'ENDING SOON',
                style: GoogleFonts.racingSansOne(
                  color: AppColors.accent,
                  fontSize: 13,
                  letterSpacing: 1.5,
                ),
              ).animate(onPlay: (c) => c.repeat(reverse: true))
               .fadeIn(duration: 600.ms)
               .shimmer(color: Colors.white, duration: 1200.ms),
              const Spacer(),
              const Icon(Icons.arrow_forward_ios, color: Colors.white30, size: 12),
            ],
          ),
        ),
        
        SizedBox(
          height: 220,
          child: PageView.builder(
            controller: _pageController,
            itemCount: events.length,
            physics: const BouncingScrollPhysics(),
            itemBuilder: (context, index) {
              final event = events[index];
              // Calculate scaling for 3D effect
              // We use an AnimatedBuilder logic implicitly by rebuilding on scroll logic if needed,
              // but for simplicity with PageView, we can use the active index differentiation.
              final bool isActive = index == _currentPage;
              
              return AnimatedContainer(
                duration: 300.ms,
                curve: Curves.easeOutBack,
                transform: Matrix4.diagonal3Values(
                  isActive ? 1.1 : 0.85,
                  isActive ? 1.1 : 0.85,
                  1.0,
                ),
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EventDetailPage(event: event),
                      ),
                    );
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                    // Circular Poster
                    Container(
                      height: 140,
                      width: 140,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          if (isActive)
                            BoxShadow(
                              color: AppColors.accent.withValues(alpha: 0.5),
                              blurRadius: 24,
                              spreadRadius: 3,
                            ),
                          if (isActive)
                            BoxShadow(
                              color: AppColors.neonCyan.withValues(alpha: 0.1),
                              blurRadius: 40,
                            ),
                          const BoxShadow(
                            color: Colors.black54,
                            blurRadius: 10,
                            offset: Offset(0, 5),
                          ),
                        ],
                        border: Border.all(
                          color: isActive ? AppColors.accent : Colors.white12,
                          width: 3,
                        ),
                        image: DecorationImage(
                          image: NetworkImage(event.imageUrl),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Title
                    Text(
                      event.title,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    // Timer
                    Text(
                      event.timeLeft,
                      style: TextStyle(
                        color: isActive ? AppColors.accent : Colors.white54,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
