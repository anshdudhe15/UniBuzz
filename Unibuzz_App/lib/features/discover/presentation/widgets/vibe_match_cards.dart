import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/page_transitions.dart';
import '../../../events/models/event_model.dart';
import '../../../events/presentation/pages/event_detail_page.dart';
import '../../../events/presentation/pages/solo_registration_page.dart';
import '../../../events/presentation/pages/create_team_page.dart';

/// Tinder-style stacked event cards.
/// Swipe RIGHT -> 3D card flip revealing event details + REGISTER NOW.
/// Swipe LEFT -> skip. Swipe UP -> instant detail page.
class VibeMatchCards extends StatefulWidget {
  final List<EventModel> events;

  const VibeMatchCards({super.key, required this.events});

  @override
  State<VibeMatchCards> createState() => _VibeMatchCardsState();
}

class _VibeMatchCardsState extends State<VibeMatchCards>
    with TickerProviderStateMixin {
  int _topIndex = 0;
  Offset _dragOffset = Offset.zero;
  bool _isDragging = false;

  late AnimationController _flingController;
  Animation<Offset>? _flingAnimation;
  _SwipeResult? _pendingSwipe;

  // Flip animation
  late AnimationController _flipController;
  bool _isFlipped = false;

  @override
  void initState() {
    super.initState();
    _flingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _onSwipeComplete();
        }
      });

    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
  }

  @override
  void dispose() {
    _flingController.dispose();
    _flipController.dispose();
    super.dispose();
  }

  void _onSwipeComplete() {
    if (_pendingSwipe == _SwipeResult.right) {
      // Instead of dismissing, trigger flip
      HapticFeedback.heavyImpact();
      _flipController.forward(from: 0);
      setState(() {
        _isFlipped = true;
        _dragOffset = Offset.zero;
        _pendingSwipe = null;
      });
      return;
    }
    // Left swipe -> dismiss card
    setState(() {
      _topIndex = (_topIndex + 1).clamp(0, widget.events.length - 1);
      _dragOffset = Offset.zero;
      _pendingSwipe = null;
    });
  }

  void _closeFlip() {
    _flipController.reverse().then((_) {
      if (mounted) setState(() => _isFlipped = false);
    });
  }

  void _skipAfterFlip() {
    _flipController.reverse().then((_) {
      if (mounted) {
        setState(() {
          _isFlipped = false;
          _topIndex = (_topIndex + 1).clamp(0, widget.events.length - 1);
        });
      }
    });
  }

  void _onPanStart(DragStartDetails _) {
    if (_isFlipped) return;
    _flingController.stop();
    setState(() => _isDragging = true);
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_isFlipped) return;
    setState(() {
      _dragOffset += details.delta;
    });
  }

  void _onPanEnd(DragEndDetails details) {
    if (_isFlipped) return;
    _isDragging = false;
    final dx = _dragOffset.dx;
    final dy = _dragOffset.dy;
    final screenW = MediaQuery.of(context).size.width;

    if (dx > screenW * 0.30) {
      // Right swipe -> flip (animate back to center, then flip)
      _pendingSwipe = _SwipeResult.right;
      HapticFeedback.lightImpact();
      _animateTo(Offset.zero);
    } else if (dx < -screenW * 0.30) {
      // Left swipe -> dismiss
      final target = Offset(-screenW * 1.5, _dragOffset.dy);
      _pendingSwipe = _SwipeResult.left;
      HapticFeedback.lightImpact();
      _animateTo(target);
    } else if (dy < -120) {
      // Swipe up -> details page
      HapticFeedback.mediumImpact();
      setState(() => _dragOffset = Offset.zero);
      if (_topIndex < widget.events.length) {
        Navigator.push(
          context,
          SlideUpRoute(page: EventDetailPage(event: widget.events[_topIndex])),
        );
      }
    } else {
      _animateTo(Offset.zero);
    }
  }

  void _animateTo(Offset target) {
    _flingAnimation = Tween<Offset>(
      begin: _dragOffset,
      end: target,
    ).animate(CurvedAnimation(
      parent: _flingController,
      curve: Curves.easeOutCubic,
    ));
    _flingAnimation!.addListener(() {
      setState(() => _dragOffset = _flingAnimation!.value);
    });
    _flingController.forward(from: 0);
  }

  void _navigateToRegister(EventModel event) {
    final page = event.isTeamEvent
        ? CreateTeamPage(event: event)
        : SoloRegistrationPage(event: event);
    Navigator.push(context, SlideUpRoute(page: page));
  }

  @override
  Widget build(BuildContext context) {
    if (widget.events.isEmpty || _topIndex >= widget.events.length) {
      return SizedBox(
        height: 360,
        child: Center(
          child: Text(
            'No more events to discover!',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 14),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'VIBE OR SKIP',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.35),
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.8,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.neonPink.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.neonPink.withValues(alpha: 0.25)),
                  ),
                  child: Text(
                    '${widget.events.length - _topIndex} left',
                    style: TextStyle(
                      color: AppColors.neonPink,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        // Card stack
        SizedBox(
          height: 360,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              // Background cards (2 behind)
              for (int i = min(_topIndex + 2, widget.events.length - 1);
                  i > _topIndex;
                  i--)
                _buildBackCard(i),

              // Top card (draggable + flippable)
              _buildFlippableTopCard(),

              // Swipe hint overlay
              if (_isDragging && _dragOffset.dx.abs() > 40 && !_isFlipped)
                _buildSwipeHint(),
            ],
          ),
        ),
        // Hint text
        if (!_isFlipped)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _hintIcon(Icons.close_rounded, 'SKIP', Colors.white.withValues(alpha: 0.25)),
                const SizedBox(width: 24),
                _hintIcon(Icons.arrow_upward_rounded, 'DETAILS', Colors.white.withValues(alpha: 0.25)),
                const SizedBox(width: 24),
                _hintIcon(Icons.touch_app_rounded, 'REGISTER', AppColors.neonPink.withValues(alpha: 0.4)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _hintIcon(IconData icon, String label, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(color: color, fontSize: 8, fontWeight: FontWeight.w700, letterSpacing: 0.8)),
      ],
    );
  }

  Widget _buildBackCard(int index) {
    final offset = index - _topIndex;
    final scale = 1.0 - offset * 0.05;
    final yOffset = offset * 10.0;

    return Positioned(
      left: 24,
      right: 24,
      child: Transform.translate(
        offset: Offset(0, yOffset),
        child: Transform.scale(
          scale: scale,
          child: Opacity(
            opacity: 1.0 - offset * 0.2,
            child: _EventCardFront(event: widget.events[index]),
          ),
        ),
      ),
    );
  }

  Widget _buildFlippableTopCard() {
    final event = widget.events[_topIndex];
    final rotation = _isFlipped ? 0.0 : _dragOffset.dx / 800;

    return Positioned(
      left: 24,
      right: 24,
      child: GestureDetector(
        onPanStart: _onPanStart,
        onPanUpdate: _onPanUpdate,
        onPanEnd: _onPanEnd,
        child: AnimatedBuilder(
          animation: _flipController,
          builder: (context, _) {
            final flipValue = _flipController.value;
            // Map 0..1 to 0..pi (full Y-rotation)
            final angle = flipValue * pi;
            final isFrontVisible = angle < pi / 2;

            return Transform.translate(
              offset: _isFlipped ? Offset.zero : _dragOffset,
              child: Transform.rotate(
                angle: _isFlipped ? 0.0 : rotation,
                child: Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.001) // perspective
                    ..rotateY(angle),
                  child: isFrontVisible
                  ? _EventCardFront(
                      event: event,
                      glowColor: !_isFlipped && _dragOffset.dx > 40
                          ? AppColors.neonPink.withValues(
                              alpha: (_dragOffset.dx.abs() / (MediaQuery.of(context).size.width * 0.5)).clamp(0.0, 1.0) * 0.5)
                          : !_isFlipped && _dragOffset.dx < -40
                              ? Colors.white.withValues(
                                  alpha: (_dragOffset.dx.abs() / (MediaQuery.of(context).size.width * 0.5)).clamp(0.0, 1.0) * 0.15)
                              : null,
                    )
                  : Transform(
                      // Mirror the back face so text isn't reversed
                      alignment: Alignment.center,
                      transform: Matrix4.identity()..rotateY(pi),
                      child: _EventCardBack(
                        event: event,
                        onRegister: () => _navigateToRegister(event),
                        onClose: _closeFlip,
                        onSkip: _skipAfterFlip,
                      ),
                    ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSwipeHint() {
    final isRight = _dragOffset.dx > 0;
    return Positioned.fill(
      child: IgnorePointer(
        child: Center(
          child: Transform.rotate(
            angle: isRight ? -0.3 : 0.3,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isRight ? AppColors.neonPink : Colors.white.withValues(alpha: 0.5),
                  width: 3,
                ),
              ),
              child: Text(
                isRight ? 'FLIP!' : 'SKIP',
                style: GoogleFonts.racingSansOne(
                  color: isRight ? AppColors.neonPink : Colors.white.withValues(alpha: 0.6),
                  fontSize: 32,
                  letterSpacing: 2,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum _SwipeResult { left, right }

// --- FRONT FACE ---
class _EventCardFront extends StatelessWidget {
  final EventModel event;
  final Color? glowColor;

  const _EventCardFront({required this.event, this.glowColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 340,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: glowColor ?? Colors.white.withValues(alpha: 0.08),
          width: 1.2,
        ),
        boxShadow: [
          if (glowColor != null)
            BoxShadow(color: glowColor!, blurRadius: 24, spreadRadius: 2),
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.15),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              event.imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: AppColors.surfaceLight,
                child: const Center(child: Icon(Icons.broken_image, color: Colors.white24, size: 40)),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.0),
                    Colors.black.withValues(alpha: 0.2),
                    Colors.black.withValues(alpha: 0.85),
                  ],
                  stops: const [0.0, 0.4, 1.0],
                ),
              ),
            ),
            // Category badge
            Positioned(
              top: 16,
              left: 16,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.white.withValues(alpha: 0.1),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                    ),
                    child: Text(
                      event.category.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Participant count
            Positioned(
              top: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.people_rounded, color: AppColors.accent, size: 12),
                    const SizedBox(width: 4),
                    Text(
                      '${event.participantsCount}',
                      style: TextStyle(color: AppColors.accent, fontSize: 11, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),
            // Bottom content
            Positioned(
              left: 20, right: 20, bottom: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    event.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.racingSansOne(color: Colors.white, fontSize: 24, letterSpacing: 0.4),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    event.description ?? 'An exciting campus event awaits!',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.65), fontSize: 12, height: 1.3),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(Icons.calendar_today_rounded, color: AppColors.neonCyan, size: 12),
                      const SizedBox(width: 6),
                      Text(event.date, style: TextStyle(color: AppColors.neonCyan, fontSize: 11, fontWeight: FontWeight.w600)),
                      const Spacer(),
                      if (event.isPaid)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.accent.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '\u20B9${event.feeAmount.toInt()}',
                            style: TextStyle(color: AppColors.accent, fontSize: 10, fontWeight: FontWeight.w700),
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
    );
  }
}

// --- BACK FACE (Event Details + Register) ---
class _EventCardBack extends StatelessWidget {
  final EventModel event;
  final VoidCallback onRegister;
  final VoidCallback onClose;
  final VoidCallback onSkip;

  const _EventCardBack({
    required this.event,
    required this.onRegister,
    required this.onClose,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 340,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppColors.neonPink.withValues(alpha: 0.3), width: 1.5),
        boxShadow: [
          BoxShadow(color: AppColors.neonPink.withValues(alpha: 0.2), blurRadius: 24, spreadRadius: 2),
          BoxShadow(color: AppColors.primary.withValues(alpha: 0.15), blurRadius: 20, offset: const Offset(0, 8)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Blurred poster background
            Image.network(event.imageUrl, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(color: AppColors.surfaceLight)),
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(color: Colors.black.withValues(alpha: 0.75)),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top row: close + skip
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: onClose,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.08),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                          ),
                          child: Icon(Icons.flip_rounded, color: Colors.white.withValues(alpha: 0.6), size: 18),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: AppColors.neonPink.withValues(alpha: 0.12),
                          border: Border.all(color: AppColors.neonPink.withValues(alpha: 0.25)),
                        ),
                        child: Text(
                          event.isTeamEvent ? 'TEAM EVENT' : 'SOLO EVENT',
                          style: TextStyle(color: AppColors.neonPink, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 0.8),
                        ),
                      ),
                      GestureDetector(
                        onTap: onSkip,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.08),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                          ),
                          child: Icon(Icons.close_rounded, color: Colors.white.withValues(alpha: 0.6), size: 18),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Event title
                  Text(
                    event.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.racingSansOne(color: Colors.white, fontSize: 22, letterSpacing: 0.4),
                  ),
                  const SizedBox(height: 10),
                  // Info chips
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _infoChip(Icons.calendar_today_rounded, event.date, AppColors.neonCyan),
                      _infoChip(Icons.access_time_rounded, event.time, AppColors.neonCyan),
                      _infoChip(Icons.location_on_rounded, event.venue, AppColors.accent),
                      if (event.isTeamEvent)
                        _infoChip(Icons.group_rounded, '${event.minTeamSize}-${event.maxTeamSize} members', AppColors.neonPink),
                      if (event.isPaid)
                        _infoChip(Icons.currency_rupee_rounded, '\u20B9${event.feeAmount.toInt()}', AppColors.accent),
                      _infoChip(Icons.people_rounded, '${event.participantsCount} joined', AppColors.primary),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Description
                  Expanded(
                    child: Text(
                      event.description ?? 'An exciting campus event -- get ready to participate!',
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.55), fontSize: 12, height: 1.4),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // REGISTER NOW button
                  GestureDetector(
                    onTap: () {
                      HapticFeedback.mediumImpact();
                      onRegister();
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        color: AppColors.neonPink,
                        border: Border.all(
                          color: AppColors.neonPink,
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(color: AppColors.neonPink.withValues(alpha: 0.5), blurRadius: 20, spreadRadius: 2),
                          BoxShadow(color: AppColors.neonPink.withValues(alpha: 0.3), blurRadius: 30, spreadRadius: 4),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.rocket_launch_rounded, color: Colors.white, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            'REGISTER NOW',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 11),
          const SizedBox(width: 5),
          Text(
            text,
            style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
