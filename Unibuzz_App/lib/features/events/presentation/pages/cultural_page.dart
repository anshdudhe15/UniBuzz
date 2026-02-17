import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../../../core/widgets/particle_field.dart';
import '../../../../core/widgets/filter_sort_bar.dart';
import '../../../events/models/event_model.dart';
import '../../../events/services/event_service.dart';
import '../widgets/category_event_card.dart';

class CulturalPage extends StatefulWidget {
  const CulturalPage({super.key});

  @override
  State<CulturalPage> createState() => _CulturalPageState();
}

class _CulturalPageState extends State<CulturalPage> with SingleTickerProviderStateMixin {
  final EventService _eventService = EventService();
  List<EventModel> _allEvents = [];
  bool _isLoading = true;
  
  String _selectedFilter = 'All';
  String _selectedSort = 'Ending Soon';
  late AnimationController _glowController;

  static const _filters = ['All', 'Dance', 'Music', 'Drama', 'Art', 'Literary'];
  static const _sorts = ['Ending Soon', 'Newest', 'Free First', 'Team Events'];

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat(reverse: true);
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    try {
      final cultural = await _eventService.getEventsByType('cultural');
      final musical = await _eventService.getEventsByType('musical');
      final dance = await _eventService.getEventsByType('dance');
      final art = await _eventService.getEventsByType('art');
      if (mounted) {
        setState(() {
          _allEvents = [...cultural, ...musical, ...dance, ...art];
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading cultural events: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  List<EventModel> get _filteredEvents {
    var events = _allEvents;
    if (_selectedFilter != 'All') {
      events = events.where((e) =>
          e.name.toLowerCase().contains(_selectedFilter.toLowerCase()) ||
          (e.description ?? '').toLowerCase().contains(_selectedFilter.toLowerCase())).toList();
    }
    return events;
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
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
    
    final events = _filteredEvents;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const Positioned.fill(child: ParticleField(particleCount: 25)),

          // Pink / warm ambient glow
          Positioned(
            top: -60,
            right: -50,
            child: AnimatedBuilder(
              animation: _glowController,
              builder: (context, _) => Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [
                    AppColors.neonPink.withValues(alpha: 0.10 + _glowController.value * 0.06),
                    Colors.transparent,
                  ]),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            left: -40,
            child: AnimatedBuilder(
              animation: _glowController,
              builder: (context, _) => Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [
                    const Color(0xFFFF6B35).withValues(alpha: 0.07 + _glowController.value * 0.04),
                    Colors.transparent,
                  ]),
                ),
              ),
            ),
          ),

          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverAppBar(
                expandedHeight: 180,
                pinned: true,
                backgroundColor: Colors.transparent,
                surfaceTintColor: Colors.transparent,
                leading: _buildBackButton(),
                flexibleSpace: FlexibleSpaceBar(
                  collapseMode: CollapseMode.parallax,
                  background: _buildHeader(),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: FilterSortBar(
                    filters: _filters,
                    selectedFilter: _selectedFilter,
                    onFilterSelected: (f) => setState(() => _selectedFilter = f),
                    sortOptions: _sorts,
                    selectedSort: _selectedSort,
                    onSortSelected: (s) => setState(() => _selectedSort = s),
                    accentColor: AppColors.neonPink,
                  ),
                ),
              ),
              SliverToBoxAdapter(child: _buildGenreChips()),
              if (events.isEmpty)
                SliverFillRemaining(child: _buildEmpty())
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => CategoryEventCard(
                      event: events[index],
                      variant: CategoryCardVariant.standard,
                      accentColor: AppColors.neonPink,
                    ).animate().fadeIn(delay: Duration(milliseconds: 80 * index)).slideY(begin: 0.05, end: 0),
                    childCount: events.length,
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 40)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBackButton() {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: GlassContainer(
        borderRadius: BorderRadius.circular(14),
        child: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.white, size: 18),
          onPressed: () {
            HapticFeedback.lightImpact();
            Navigator.pop(context);
          },
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 100, 20, 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.neonPink.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.neonPink.withValues(alpha: 0.3)),
                ),
                child: Icon(Icons.theater_comedy_rounded, size: 22, color: AppColors.neonPink),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [AppColors.neonPink, Color(0xFFFF6B35)],
                  ).createShader(bounds),
                  child: Text(
                    'Cultural',
                    style: GoogleFonts.racingSansOne(fontSize: 32, color: AppColors.white, letterSpacing: 1),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Express. Perform. Inspire.',
            style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: -0.1, end: 0);
  }

  Widget _buildGenreChips() {
    final genres = [
      _GenreItem(label: 'Dance', color: const Color(0xFFFF4DA6), icon: Icons.music_note_rounded),
      _GenreItem(label: 'Music', color: const Color(0xFFFF6B35), icon: Icons.music_note_rounded),
      _GenreItem(label: 'Drama', color: const Color(0xFF9B5FFF), icon: Icons.theater_comedy_rounded),
      _GenreItem(label: 'Art', color: const Color(0xFF00E5FF), icon: Icons.palette_rounded),
      _GenreItem(label: 'Literary', color: const Color(0xFFC6FF33), icon: Icons.menu_book_rounded),
    ];

    return SizedBox(
      height: 70,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        scrollDirection: Axis.horizontal,
        itemCount: genres.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final g = genres[i];
          return GlassContainer(
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _selectedFilter = _selectedFilter == g.label ? 'All' : g.label);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: _selectedFilter == g.label
                      ? Border.all(color: g.color.withValues(alpha: 0.6), width: 1.5)
                      : null,
                ),
                child: Row(
                  children: [
                    Icon(g.icon, size: 20, color: AppColors.white),
                    const SizedBox(width: 8),
                    Text(g.label, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.white)),
                  ],
                ),
              ),
            ),
          ).animate().fadeIn(delay: Duration(milliseconds: 60 * i)).scaleXY(begin: 0.9, end: 1);
        },
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.theater_comedy_rounded, size: 48, color: AppColors.neonPink),
          const SizedBox(height: 12),
          Text('No cultural events found', style: GoogleFonts.poppins(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

class _GenreItem {
  final IconData icon;
  final String label;
  final Color color;
  const _GenreItem({required this.icon, required this.label, required this.color});
}
