import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';

/// A glassmorphic search bar with typewriter-cycling placeholder text
/// and an animated neon border that cycles through accent colors.
class MorphingSearchBar extends StatefulWidget {
  final ValueChanged<String> onSearch;
  final VoidCallback? onTap;

  const MorphingSearchBar({
    super.key,
    required this.onSearch,
    this.onTap,
  });

  @override
  State<MorphingSearchBar> createState() => _MorphingSearchBarState();
}

class _MorphingSearchBarState extends State<MorphingSearchBar>
    with SingleTickerProviderStateMixin {
  static const _hints = [
    'find your next obsession...',
    'hackathons near you...',
    'who\'s mentoring AI?',
    'dance battles this week...',
    'explore robotics events...',
    'startup pitch nights...',
  ];

  int _hintIndex = 0;
  String _displayedHint = '';
  int _charIndex = 0;
  bool _typing = true;
  Timer? _typeTimer;
  Timer? _cycleTimer;

  late final AnimationController _glowController;
  final _focusNode = FocusNode();
  final _controller = TextEditingController();
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat();
    _focusNode.addListener(() {
      setState(() => _isFocused = _focusNode.hasFocus);
    });
    _startTypewriter();
  }

  void _startTypewriter() {
    _typeTimer?.cancel();
    _typeTimer = Timer.periodic(const Duration(milliseconds: 60), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_isFocused) return;

      final currentHint = _hints[_hintIndex];

      if (_typing) {
        if (_charIndex < currentHint.length) {
          setState(() {
            _charIndex++;
            _displayedHint = currentHint.substring(0, _charIndex);
          });
        } else {
          _typing = false;
          // Pause at full text
          _typeTimer?.cancel();
          _cycleTimer = Timer(const Duration(milliseconds: 2000), () {
            if (mounted) {
              _typing = false;
              _startErasing();
            }
          });
        }
      }
    });
  }

  void _startErasing() {
    _typeTimer?.cancel();
    _typeTimer = Timer.periodic(const Duration(milliseconds: 30), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_charIndex > 0) {
        setState(() {
          _charIndex--;
          _displayedHint =
              _hints[_hintIndex].substring(0, _charIndex);
        });
      } else {
        timer.cancel();
        _hintIndex = (_hintIndex + 1) % _hints.length;
        _typing = true;
        _startTypewriter();
      }
    });
  }

  @override
  void dispose() {
    _typeTimer?.cancel();
    _cycleTimer?.cancel();
    _glowController.dispose();
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _glowController,
      builder: (context, child) {
        // Neon border color cycles between accent colors
        final t = _glowController.value;
        final color = Color.lerp(
          Color.lerp(AppColors.neonCyan, AppColors.primary, (t * 2).clamp(0, 1)),
          Color.lerp(AppColors.primary, AppColors.neonCyan, ((t - 0.5) * 2).clamp(0, 1)),
          t < 0.5 ? 0 : 1,
        )!;

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: _isFocused ? 0.35 : 0.15),
                blurRadius: _isFocused ? 24 : 12,
                spreadRadius: _isFocused ? 2 : 0,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  color: Colors.white.withValues(alpha: 0.06),
                  border: Border.all(
                    color: color.withValues(alpha: 0.4),
                    width: 1.2,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.search_rounded,
                      color: color.withValues(alpha: 0.7),
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        focusNode: _focusNode,
                        onChanged: widget.onSearch,
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                        ),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: _isFocused ? 'Search events, mentors...' : _displayedHint,
                          hintStyle: GoogleFonts.poppins(
                            color: Colors.white.withValues(alpha: 0.28),
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                    if (_controller.text.isNotEmpty)
                      GestureDetector(
                        onTap: () {
                          _controller.clear();
                          widget.onSearch('');
                        },
                        child: Icon(
                          Icons.close_rounded,
                          color: Colors.white.withValues(alpha: 0.4),
                          size: 18,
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
