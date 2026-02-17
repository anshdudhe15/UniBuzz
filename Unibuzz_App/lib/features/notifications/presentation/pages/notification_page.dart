import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/particle_field.dart';
import '../../models/notification_model.dart';
import '../../services/notification_service.dart';
import '../widgets/notification_card.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  final NotificationService _notificationService = NotificationService();
  List<NotificationModel> _notifications = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    try {
      final raw = await _notificationService.getNotifications();
      if (!mounted) return;
      setState(() {
        _notifications = raw.map((n) {
          // Map DB notification_type to NotificationType enum
          NotificationType type = NotificationType.newEvent;
          final dbType = (n['notification_type'] ?? '').toString().toLowerCase();
          
          // Map new notification types
          if (dbType == 'event_registered') {
            type = NotificationType.eventRegistered;
          } else if (dbType == 'event_reminder_24h') {
            type = NotificationType.eventReminder24h;
          } else if (dbType == 'event_reminder_1h') {
            type = NotificationType.eventReminder1h;
          } else if (dbType == 'event_starting') {
            type = NotificationType.eventStarting;
          } else if (dbType == 'event_cancelled') {
            type = NotificationType.eventCancelled;
          } else if (dbType == 'event_rescheduled') {
            type = NotificationType.eventRescheduled;
          } else if (dbType == 'certificate_issued') {
            type = NotificationType.certificateIssued;
          } else if (dbType == 'team_invite') {
            type = NotificationType.teamInvite;
          } else if (dbType == 'event_update') {
            type = NotificationType.eventUpdate;
          } else if (dbType == 'attendance_marked') {
            type = NotificationType.attendanceMarked;
          } else if (dbType.contains('ending') || dbType.contains('soon')) {
            type = NotificationType.endingSoon;
          } else if (dbType.contains('remind')) {
            type = NotificationType.reminder;
          }

          // Format timestamp
          final createdAt = n['created_at'] ?? '';
          String timeStr = '';
          try {
            final dt = DateTime.parse(createdAt);
            final diff = DateTime.now().difference(dt);
            if (diff.inMinutes < 1) {
              timeStr = 'Just now';
            } else if (diff.inMinutes < 60) {
              timeStr = '${diff.inMinutes}m ago';
            } else if (diff.inHours < 24) {
              timeStr = '${diff.inHours}h ago';
            } else if (diff.inDays < 7) {
              timeStr = '${diff.inDays}d ago';
            } else {
              timeStr = '${(diff.inDays / 7).floor()}w ago';
            }
          } catch (_) {
            timeStr = 'Recently';
          }

          return NotificationModel(
            id: n['notification_id']?.toString() ?? '',
            title: n['title'] ?? 'Notification',
            message: n['message'] ?? '',
            time: timeStr,
            type: type,
            isUnread: !(n['is_read'] ?? false),
          );
        }).toList();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  Future<void> _markAllAsRead() async {
    final success = await _notificationService.markAllAsRead();
    if (success && mounted) {
      setState(() {
        _notifications = _notifications.map((n) => NotificationModel(
          id: n.id,
          title: n.title,
          message: n.message,
          time: n.time,
          type: n.type,
          isUnread: false,
        )).toList();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("All notifications marked as read")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final notifications = _notifications;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Ambient glow
          Positioned(
            top: -50,
            left: -40,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.neonCyan.withValues(alpha: 0.08),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scaleXY(begin: 1.0, end: 1.3, duration: 6.seconds, curve: Curves.easeInOut),
          const Positioned.fill(
            child: IgnorePointer(
              child: ParticleField(particleCount: 10, color: Colors.white, maxSize: 1.5, minSize: 0.6),
            ),
          ),
          Positioned(
            bottom: 80,
            right: -30,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.primary.withValues(alpha: 0.08),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverAppBar(
                pinned: true,
                backgroundColor: Colors.transparent,
                elevation: 0,
                expandedHeight: 80,
                collapsedHeight: 80,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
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
                          colors: [Colors.white, AppColors.neonCyan],
                        ).createShader(bounds),
                        child: Text(
                          'NOTIFICATIONS',
                          style: GoogleFonts.racingSansOne(
                            color: Colors.white,
                            fontSize: 22,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.check_circle_outline, color: Colors.white54),
                    tooltip: "Mark all as read",
                    onPressed: _markAllAsRead,
                  ),
                ],
              ),
              if (_isLoading)
                const SliverFillRemaining(
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                )
              else if (notifications.isEmpty)
                SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.notifications_off_outlined,
                            size: 60, color: Colors.white24),
                        const SizedBox(height: 20),
                        Text(
                          "You're all caught up",
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.5),
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final note = notifications[index];
                        return NotificationCard(notification: note)
                            .animate()
                            .fade(delay: (60 * index).ms, duration: 400.ms)
                            .slideX(begin: 0.05, end: 0, curve: Curves.easeOut);
                      },
                      childCount: notifications.length,
                    ),
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 50)),
            ],
          ),
        ],
      ),
    );
  }
}
