import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../../../core/widgets/particle_field.dart';
import '../../models/club_model.dart';

class ClubDetailPage extends StatelessWidget {
  final ClubModel club;

  const ClubDetailPage({super.key, required this.club});

  Color get _deptColor {
    switch (club.department) {
      case 'CSE':
        return AppColors.neonCyan;
      case 'CSE_AI_ML':
        return AppColors.neonPurple;
      case 'IT':
        return AppColors.accent;
      case 'ENTC':
        return AppColors.neonPink;
      case 'MECH':
        return const Color(0xFFFF6B35);
      case 'CIVIL':
        return const Color(0xFF4CAF50);
      default:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // ── Ambient glow orbs ──
          Positioned(
            top: -80,
            right: -60,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _deptColor.withValues(alpha: 0.12),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 100,
            left: -60,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 70, sigmaY: 70),
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withValues(alpha: 0.06),
                ),
              ),
            ),
          ),

          // ── Floating particles ──
          const Positioned.fill(
            child: IgnorePointer(
              child: ParticleField(
                particleCount: 12,
                color: Colors.white,
                maxSize: 1.5,
                minSize: 0.5,
              ),
            ),
          ),

          // ── Content ──
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // ── Hero image ──
              SliverAppBar(
                expandedHeight: 280,
                pinned: true,
                backgroundColor: AppColors.background,
                surfaceTintColor: Colors.transparent,
                leading: _buildBackButton(context),
                flexibleSpace: FlexibleSpaceBar(
                  collapseMode: CollapseMode.parallax,
                  background: _buildHeroImage(),
                ),
              ),

              // ── Club info ──
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),

                      // Badge + Department
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                            decoration: BoxDecoration(
                              color: _deptColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: _deptColor.withValues(alpha: 0.3)),
                            ),
                            child: Text(
                              club.departmentLabel,
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: _deptColor,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.people_rounded, size: 13, color: Colors.white.withValues(alpha: 0.6)),
                                const SizedBox(width: 5),
                                Text(
                                  '${club.memberCountLabel} members',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white.withValues(alpha: 0.6),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.05, end: 0),

                      const SizedBox(height: 16),

                      // Club Name
                      ShaderMask(
                        shaderCallback: (bounds) => LinearGradient(
                          colors: [Colors.white, _deptColor],
                        ).createShader(bounds),
                        child: Text(
                          club.name,
                          style: GoogleFonts.racingSansOne(
                            fontSize: 32,
                            color: Colors.white,
                            letterSpacing: 1,
                          ),
                        ),
                      ).animate().fadeIn(duration: 500.ms, delay: 100.ms).slideY(begin: 0.05, end: 0),

                      const SizedBox(height: 24),

                      // ── Achievements Section ──
                      if (club.achievements != null && club.achievements!.isNotEmpty) ...[
                        _buildSectionTitle('ACHIEVEMENTS', Icons.emoji_events_rounded),
                        const SizedBox(height: 12),
                        _buildAchievements(),
                        const SizedBox(height: 28),
                      ],

                      // ── About Section ──
                      _buildSectionTitle('ABOUT THE CLUB', Icons.info_outline_rounded),
                      const SizedBox(height: 12),
                      _buildAboutSection(),
                      const SizedBox(height: 28),

                      // ── Club Mentor Section ──
                      if (club.mentorName != null || club.mentorId != null) ...[
                        _buildSectionTitle('CLUB MENTOR', Icons.school_rounded),
                        const SizedBox(height: 12),
                        _buildMentorCard(),
                        const SizedBox(height: 28),
                      ],

                      // ── Join Button ──
                      _buildJoinButton(),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBackButton(BuildContext context) {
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

  Widget _buildHeroImage() {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.network(
          club.safeLogoUrl,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            color: _deptColor.withValues(alpha: 0.1),
            child: Center(
              child: Icon(Icons.groups_rounded, color: _deptColor, size: 64),
            ),
          ),
        ),
        // Gradient overlay from bottom
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.3),
                  AppColors.background,
                ],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
          ),
        ),
        // Neon bottom edge glow
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            height: 3,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  _deptColor.withValues(alpha: 0.0),
                  _deptColor,
                  _deptColor.withValues(alpha: 0.0),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: _deptColor.withValues(alpha: 0.5),
                  blurRadius: 12,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 16, color: _deptColor),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Colors.white.withValues(alpha: 0.5),
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  _deptColor.withValues(alpha: 0.3),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ],
    ).animate().fadeIn(duration: 400.ms, delay: 200.ms);
  }

  Widget _buildAchievements() {
    return Column(
      children: (club.achievements ?? []).asMap().entries.map((entry) {
        final i = entry.key;
        final achievement = entry.value;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: GlassContainer(
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _deptColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: _deptColor.withValues(alpha: 0.2)),
                    ),
                    child: Icon(Icons.star_rounded, size: 16, color: _deptColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      achievement,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Colors.white.withValues(alpha: 0.8),
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ).animate().fadeIn(delay: Duration(milliseconds: 250 + (i * 80))).slideX(begin: 0.05, end: 0);
      }).toList(),
    );
  }

  Widget _buildAboutSection() {
    return GlassContainer(
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Text(
          club.aboutText,
          style: GoogleFonts.poppins(
            fontSize: 13.5,
            color: Colors.white.withValues(alpha: 0.7),
            height: 1.6,
          ),
        ),
      ),
    ).animate().fadeIn(duration: 400.ms, delay: 300.ms).slideY(begin: 0.03, end: 0);
  }

  Widget _buildMentorCard() {
    final name = club.mentorName ?? 'Assigned Mentor';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';

    return GlassContainer(
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Mentor avatar with glow ring
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: _deptColor.withValues(alpha: 0.3),
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: CircleAvatar(
                radius: 26,
                backgroundColor: _deptColor.withValues(alpha: 0.2),
                child: CircleAvatar(
                  radius: 23,
                  backgroundColor: AppColors.background,
                  child: Text(
                    initial,
                    style: GoogleFonts.racingSansOne(
                      fontSize: 20,
                      color: _deptColor,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Club Mentor • Faculty Advisor',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: _deptColor.withValues(alpha: 0.8),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _deptColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.verified_rounded, size: 20, color: _deptColor),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 400.ms, delay: 350.ms).slideY(begin: 0.03, end: 0);
  }

  Widget _buildJoinButton() {
    return Builder(
      builder: (context) {
        return GestureDetector(
          onTap: () {
            HapticFeedback.mediumImpact();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Join request sent to ${club.name}!',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                ),
                backgroundColor: _deptColor,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            );
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [_deptColor, _deptColor.withValues(alpha: 0.7)],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: _deptColor.withValues(alpha: 0.4),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.group_add_rounded, color: Colors.black, size: 20),
                const SizedBox(width: 10),
                Text(
                  'JOIN ${club.name.toUpperCase()}',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Colors.black,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
        ).animate().fadeIn(duration: 500.ms, delay: 400.ms).slideY(begin: 0.08, end: 0);
      },
    );
  }
}
