import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';

/// A rotating 3D card carousel for "Explore Campus Vibes" categories.
class HeroCategorySection extends StatefulWidget {
  final void Function(String category) onCategoryTap;
  final void Function(String category)? onCategoryLongPress;

  const HeroCategorySection({
    super.key,
    required this.onCategoryTap,
    this.onCategoryLongPress,
  });

  @override
  State<HeroCategorySection> createState() => _HeroCategorySectionState();
}

class _HeroCategorySectionState extends State<HeroCategorySection>
    with SingleTickerProviderStateMixin {
  late final PageController _pageController;
  late final AnimationController _autoPlayCtrl;
  double _currentPage = 0;

  static const _categories = [
    CategoryItem('Hackathons', Icons.terminal_rounded, AppColors.neonCyan),
    CategoryItem('Cultural', Icons.theater_comedy_rounded, AppColors.neonPink),
    CategoryItem('Sports', Icons.sports_basketball_rounded, AppColors.accent),
    CategoryItem('Gaming', Icons.videogame_asset_rounded, AppColors.neonPurple),
    CategoryItem('Sessions', Icons.school_rounded, Color(0xFF00E676)),
    CategoryItem('Mentors', Icons.psychology_rounded, Color(0xFFFFAB00)),
    CategoryItem('Clubs', Icons.groups_rounded, AppColors.neonCyan),
    CategoryItem('Fests', Icons.celebration_rounded, AppColors.neonPink),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      viewportFraction: 0.42,
      initialPage: 1000,
    );
    _currentPage = 1000;

    _autoPlayCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3500),
    );
    _autoPlayCtrl.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _nextPage();
        _autoPlayCtrl.reset();
        _autoPlayCtrl.forward();
      }
    });
    _autoPlayCtrl.forward();

    _pageController.addListener(() {
      setState(() {
        _currentPage = _pageController.page ?? _currentPage;
      });
    });
  }

  void _nextPage() {
    if (_pageController.hasClients) {
      _pageController.animateToPage(
        (_currentPage.round() + 1),
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _autoPlayCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppColors.neonCyan, AppColors.accent],
                  ),
                  borderRadius: BorderRadius.circular(2),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.neonCyan.withValues(alpha: 0.5),
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'EXPLORE CAMPUS VIBES',
                style: GoogleFonts.racingSansOne(
                  color: Colors.white,
                  fontSize: 18,
                  letterSpacing: 1.2,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.neonCyan.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.neonCyan.withValues(alpha: 0.2)),
                ),
                child: Text(
                  '${_categories.length} VIBES',
                  style: TextStyle(
                    color: AppColors.neonCyan.withValues(alpha: 0.8),
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
            ],
          ),
        )
            .animate()
            .fadeIn(duration: 500.ms)
            .slideY(begin: 0.06, end: 0),

        const SizedBox(height: 18),

        // 3D Carousel
        SizedBox(
          height: 200,
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (_) {
              _autoPlayCtrl.reset();
              _autoPlayCtrl.forward();
            },
            itemBuilder: (context, index) {
              final catIndex = index % _categories.length;
              final cat = _categories[catIndex];
              final diff = (_currentPage - index);

              final absDiff = diff.abs();
              final scale = (1.0 - (absDiff * 0.15)).clamp(0.7, 1.0);
              final rotateY = diff * 0.35;
              final opacity = (1.0 - absDiff * 0.3).clamp(0.3, 1.0);
              final translateZ = -absDiff * 30;

              return AnimatedOpacity(
                  duration: const Duration(milliseconds: 200),
                  opacity: opacity,
                  child: Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.001)
                      ..rotateY(rotateY)
                      ..scale(scale)
                      ..translate(0.0, 0.0, translateZ),
                    child: _CarouselCard(
                      category: cat,
                      isCenter: absDiff < 0.5,
                      onTap: () {
                        HapticFeedback.lightImpact();
                        widget.onCategoryTap(cat.label);
                      },
                      onLongPress: () {
                        HapticFeedback.mediumImpact();
                        widget.onCategoryLongPress?.call(cat.label);
                      },
                    ),
                  ),
                );
            },
          ),
        ),

        const SizedBox(height: 14),

        // Dot indicator
        Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(_categories.length, (i) {
              final activeCatIndex = _currentPage.round() % _categories.length;
              final isActive = i == activeCatIndex;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: isActive ? 20 : 6,
                height: 6,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3),
                  color: isActive
                      ? _categories[i].accentColor
                      : Colors.white.withValues(alpha: 0.15),
                  boxShadow: isActive
                      ? [
                          BoxShadow(
                            color: _categories[i].accentColor.withValues(alpha: 0.5),
                            blurRadius: 8,
                            spreadRadius: 1,
                          ),
                        ]
                      : null,
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}

class _CarouselCard extends StatefulWidget {
  final CategoryItem category;
  final bool isCenter;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const _CarouselCard({
    required this.category,
    required this.isCenter,
    this.onTap,
    this.onLongPress,
  });

  @override
  State<_CarouselCard> createState() => _CarouselCardState();
}

class _CarouselCardState extends State<_CarouselCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _glowCtrl;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _glowCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.category.accentColor;

    return AnimatedBuilder(
      animation: _glowCtrl,
      builder: (context, child) {
        final glowIntensity = widget.isCenter
            ? 0.2 + (_glowCtrl.value * 0.15)
            : 0.05 + (_glowCtrl.value * 0.05);

        return AnimatedScale(
          scale: _pressed ? 0.92 : 1.0,
          duration: const Duration(milliseconds: 100),
          child: GestureDetector(
            onTapDown: (_) => setState(() => _pressed = true),
            onTapUp: (_) {
              setState(() => _pressed = false);
              widget.onTap?.call();
            },
            onTapCancel: () => setState(() => _pressed = false),
            onLongPress: widget.onLongPress,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    color.withValues(alpha: 0.25),
                    color.withValues(alpha: 0.08),
                    Colors.black.withValues(alpha: 0.6),
                  ],
                ),
                border: Border.all(
                  color: color.withValues(alpha: widget.isCenter ? 0.5 : 0.2),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: glowIntensity * 2),
                    blurRadius: widget.isCenter ? 35 : 15,
                    spreadRadius: widget.isCenter ? 3 : 1,
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Stack(
                  children: [
                    // Animated gradient background
                    Positioned.fill(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 800),
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            center: Alignment.topLeft,
                            radius: 1.5,
                            colors: [
                              color.withValues(alpha: widget.isCenter ? 0.3 : 0.15),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Diagonal pattern overlay
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _DiagonalPatternPainter(
                          color: color.withValues(alpha: 0.08),
                          isActive: widget.isCenter,
                        ),
                      ),
                    ),
                    // Glassmorphic blur
                    BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                      child: Container(
                        color: Colors.black.withValues(alpha: 0.1),
                      ),
                    ),
                    // Content
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Icon with enhanced glow and ring
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              // Outer glow ring
                              if (widget.isCenter)
                                Container(
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: RadialGradient(
                                      colors: [
                                        color.withValues(alpha: glowIntensity * 1.2),
                                        color.withValues(alpha: glowIntensity * 0.3),
                                        Colors.transparent,
                                      ],
                                    ),
                                  ),
                                )
                                .animate(onPlay: (c) => c.repeat(reverse: true))
                                .scaleXY(begin: 1.0, end: 1.15, duration: 2.seconds),
                              // Icon container
                              Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      color.withValues(alpha: 0.25),
                                      color.withValues(alpha: 0.10),
                                    ],
                                  ),
                                  border: Border.all(
                                    color: color.withValues(alpha: widget.isCenter ? 0.5 : 0.3),
                                    width: 2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: color.withValues(alpha: glowIntensity * 0.8),
                                      blurRadius: 20,
                                      spreadRadius: 2,
                                    ),
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.3),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  widget.category.icon,
                                  color: Colors.white,
                                  size: 28,
                                  shadows: [
                                    Shadow(
                                      color: color.withValues(alpha: 0.8),
                                      blurRadius: 12,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 15),
                          // Category name with glow
                          Text(
                            widget.category.label.toUpperCase(),
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                              shadows: [
                                Shadow(
                                  color: color.withValues(alpha: widget.isCenter ? 0.6 : 0.3),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),
                          // Active indicator line
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            width: widget.isCenter ? 40 : 0,
                            height: 3,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(1.5),
                              gradient: LinearGradient(
                                colors: [
                                  Colors.transparent,
                                  color,
                                  color,
                                  Colors.transparent,
                                ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: color.withValues(alpha: 0.8),
                                  blurRadius: 10,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          // Tap hint with icon
                          AnimatedOpacity(
                            duration: const Duration(milliseconds: 300),
                            opacity: widget.isCenter ? 0.7 : 0.0,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.touch_app,
                                  color: color.withValues(alpha: 0.7),
                                  size: 10,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'TAP TO EXPLORE',
                                  style: TextStyle(
                                    color: color.withValues(alpha: 0.7),
                                    fontSize: 8,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// Custom painter for diagonal pattern
class _DiagonalPatternPainter extends CustomPainter {
  final Color color;
  final bool isActive;

  _DiagonalPatternPainter({required this.color, required this.isActive});

  @override
  void paint(Canvas canvas, Size size) {
    if (!isActive) return;
    
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    const spacing = 20.0;
    for (double i = -size.height; i < size.width + size.height; i += spacing) {
      canvas.drawLine(
        Offset(i, 0),
        Offset(i + size.height, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class CategoryItem {
  final String label;
  final IconData icon;
  final Color accentColor;

  const CategoryItem(this.label, this.icon, this.accentColor);
}
