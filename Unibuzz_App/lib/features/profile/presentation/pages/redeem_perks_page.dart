import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../../../core/widgets/particle_field.dart';

class RedeemPerksPage extends StatelessWidget {
  const RedeemPerksPage({super.key});

  static const _perks = [
    _PerkItem(
      title: '10% Off Campus Cafe',
      subtitle: 'Valid for 7 days',
      points: 200,
      icon: Icons.local_cafe_rounded,
      color: AppColors.accent,
      tag: 'POPULAR',
    ),
    _PerkItem(
      title: 'Free Event Pass',
      subtitle: 'Any upcoming event',
      points: 500,
      icon: Icons.confirmation_num_rounded,
      color: AppColors.neonCyan,
      tag: 'HOT',
    ),
    _PerkItem(
      title: 'Merchandise Voucher',
      subtitle: 'College store \$15 off',
      points: 350,
      icon: Icons.local_mall_rounded,
      color: AppColors.neonPink,
      tag: null,
    ),
    _PerkItem(
      title: 'Library Premium',
      subtitle: '1 month extended access',
      points: 150,
      icon: Icons.auto_stories_rounded,
      color: AppColors.neonPurple,
      tag: null,
    ),
    _PerkItem(
      title: 'Gym Access Pass',
      subtitle: '2 weeks unlimited',
      points: 400,
      icon: Icons.fitness_center_rounded,
      color: Color(0xFF00E676),
      tag: 'NEW',
    ),
    _PerkItem(
      title: 'Print Credits',
      subtitle: '50 pages free printing',
      points: 100,
      icon: Icons.print_rounded,
      color: Color(0xFFFFAB00),
      tag: null,
    ),
    _PerkItem(
      title: 'Food Court Coupon',
      subtitle: '\$5 meal discount',
      points: 180,
      icon: Icons.restaurant_rounded,
      color: AppColors.neonPink,
      tag: 'POPULAR',
    ),
    _PerkItem(
      title: 'Workshop Priority',
      subtitle: 'VIP seat reservation',
      points: 300,
      icon: Icons.workspace_premium_rounded,
      color: Color(0xFFFFD700),
      tag: null,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Ambient glow orbs
          Positioned(
            top: -80,
            right: -60,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.accent.withValues(alpha: 0.10),
                ),
              ),
            ),
          )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scaleXY(begin: 1.0, end: 1.3, duration: 6.seconds, curve: Curves.easeInOut),
          Positioned(
            bottom: 60,
            left: -40,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 70, sigmaY: 70),
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.neonCyan.withValues(alpha: 0.06),
                ),
              ),
            ),
          )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scaleXY(begin: 1.0, end: 1.25, duration: 8.seconds, curve: Curves.easeInOut),
          const Positioned.fill(
            child: IgnorePointer(
              child: ParticleField(particleCount: 12, color: Colors.white, maxSize: 1.5, minSize: 0.6),
            ),
          ),

          // Content
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // Header
              SliverAppBar(
                pinned: true,
                backgroundColor: Colors.transparent,
                elevation: 0,
                expandedHeight: 80,
                collapsedHeight: 80,
                leading: IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                    ),
                    child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white70, size: 16),
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
                flexibleSpace: ClipRRect(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.6),
                            Colors.black.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.only(left: 60, top: 40),
                      child: ShaderMask(
                        shaderCallback: (bounds) => const LinearGradient(
                          colors: [AppColors.accent, AppColors.neonCyan],
                        ).createShader(bounds),
                        child: Text(
                          'REDEEM PERKS',
                          style: GoogleFonts.racingSansOne(
                            color: Colors.white,
                            fontSize: 24,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Points banner
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: GlassContainer(
                    borderRadius: BorderRadius.circular(20),
                    blur: 14,
                    opacity: 0.06,
                    color: AppColors.accent,
                    glowColor: AppColors.accent,
                    glowIntensity: 0.08,
                    border: Border.all(color: AppColors.accent.withValues(alpha: 0.2)),
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.accent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(color: AppColors.accent.withValues(alpha: 0.3), blurRadius: 12),
                            ],
                          ),
                          child: const Icon(Icons.stars_rounded, color: AppColors.accent, size: 28),
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Your Points',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.5),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 2),
                            ShaderMask(
                              shaderCallback: (b) => const LinearGradient(
                                colors: [AppColors.accent, AppColors.neonCyan],
                              ).createShader(b),
                              child: Text(
                                '1,250',
                                style: GoogleFonts.racingSansOne(
                                  color: Colors.white,
                                  fontSize: 32,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [AppColors.accent, AppColors.neonCyan],
                            ),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.accent.withValues(alpha: 0.3),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                          child: Text(
                            'EARN MORE',
                            style: GoogleFonts.poppins(
                              color: Colors.black,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 500.ms)
                      .slideY(begin: 0.06, end: 0),
                ),
              ),

              // Section label
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
                  child: Row(
                    children: [
                      Container(
                        width: 4,
                        height: 18,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [AppColors.accent, AppColors.neonCyan],
                          ),
                          borderRadius: BorderRadius.circular(2),
                          boxShadow: [
                            BoxShadow(color: AppColors.accent.withValues(alpha: 0.5), blurRadius: 6),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'AVAILABLE PERKS',
                        style: GoogleFonts.racingSansOne(
                          color: Colors.white,
                          fontSize: 16,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${_perks.length} rewards',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.4),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  )
                      .animate()
                      .fadeIn(duration: 400.ms, delay: 100.ms),
                ),
              ),

              // Perks grid
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 0.82,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final perk = _perks[index];
                      return _PerkCard(perk: perk, index: index)
                          .animate(delay: (100 + index * 60).ms)
                          .fadeIn(duration: 400.ms)
                          .scaleXY(begin: 0.9, end: 1.0, curve: Curves.easeOutBack);
                    },
                    childCount: _perks.length,
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════
// PERK CARD
// ═══════════════════════════════════════════════════
class _PerkCard extends StatefulWidget {
  final _PerkItem perk;
  final int index;

  const _PerkCard({required this.perk, required this.index});

  @override
  State<_PerkCard> createState() => _PerkCardState();
}

class _PerkCardState extends State<_PerkCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final perk = widget.perk;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        HapticFeedback.lightImpact();
        _showRedeemSheet(context, perk);
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: GlassContainer(
          borderRadius: BorderRadius.circular(20),
          blur: 12,
          opacity: 0.06,
          color: perk.color,
          border: Border.all(color: perk.color.withValues(alpha: 0.18)),
          glowColor: perk.color,
          glowIntensity: 0.06,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tag + Icon row
              Row(
                children: [
                  if (perk.tag != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: perk.color.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        perk.tag!,
                        style: TextStyle(
                          color: perk.color,
                          fontSize: 8,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: perk.color.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: perk.color.withValues(alpha: 0.2),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: Icon(perk.icon, color: perk.color, size: 22),
                  ),
                ],
              ),

              const Spacer(),

              // Title
              Text(
                perk.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 4),

              // Subtitle
              Text(
                perk.subtitle,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.4),
                  fontSize: 11,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 10),

              // Points cost
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      perk.color.withValues(alpha: 0.15),
                      perk.color.withValues(alpha: 0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: perk.color.withValues(alpha: 0.2)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.stars_rounded, color: perk.color, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      '${perk.points} pts',
                      style: TextStyle(
                        color: perk.color,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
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

  void _showRedeemSheet(BuildContext context, _PerkItem perk) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: const Color(0xFF0D0D18),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              border: Border.all(color: perk.color.withValues(alpha: 0.15)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: perk.color.withValues(alpha: 0.10),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: perk.color.withValues(alpha: 0.3), blurRadius: 20),
                    ],
                  ),
                  child: Icon(perk.icon, color: perk.color, size: 32),
                ),
                const SizedBox(height: 16),
                Text(
                  perk.title,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  perk.subtitle,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 14),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.stars_rounded, color: perk.color, size: 18),
                    const SizedBox(width: 4),
                    Text(
                      '${perk.points} points',
                      style: TextStyle(
                        color: perk.color,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(ctx),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white70,
                            side: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          child: Text('Cancel', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            HapticFeedback.heavyImpact();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('${perk.title} redeemed! Check your email.'),
                                backgroundColor: perk.color.withValues(alpha: 0.9),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: perk.color,
                            foregroundColor: Colors.black,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          child: Text('Redeem', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════
// PERK DATA MODEL
// ═══════════════════════════════════════════════════
class _PerkItem {
  final String title;
  final String subtitle;
  final int points;
  final IconData icon;
  final Color color;
  final String? tag;

  const _PerkItem({
    required this.title,
    required this.subtitle,
    required this.points,
    required this.icon,
    required this.color,
    this.tag,
  });
}
