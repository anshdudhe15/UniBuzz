import '../../events/models/event_model.dart';

enum NotificationType {
  eventRegistered,
  eventReminder24h,
  eventReminder1h,
  eventStarting,
  eventCancelled,
  eventRescheduled,
  certificateIssued,
  teamInvite,
  eventUpdate,
  attendanceMarked,
  // Legacy types
  newEvent,
  endingSoon,
  reminder,
}

class NotificationModel {
  final String id;
  final String title;
  final String message;
  final String time;
  final NotificationType type;
  final bool isUnread;
  final EventModel? linkedEvent; // The event this notification relates to

  const NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.time,
    required this.type,
    this.isUnread = false,
    this.linkedEvent,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] as String,
      title: json['title'] as String,
      message: json['message'] as String,
      time: json['time'] as String,
      type: NotificationType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => NotificationType.newEvent,
      ),
      isUnread: json['is_unread'] as bool? ?? false,
      linkedEvent: json['linked_event'] != null
          ? EventModel.fromJson(json['linked_event'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'time': time,
      'type': type.name,
      'is_unread': isUnread,
      'linked_event': linkedEvent?.toJson(),
    };
  }
}
