part of 'notification_cubit.dart';

enum StateNotifiCation { init, loading, success, failure }

class NotificationState {
  final StateNotifiCation state;
  final List<dynamic> notifications;
  final String message;
  final int total;

  const NotificationState(
      {this.state = StateNotifiCation.init,
      this.notifications = const [],
      this.total = 0,
      this.message = ''});

  NotificationState copyWith({
    StateNotifiCation? state,
    List<dynamic>? notifications,
    int? total,
    String? message,
  }) {
    return NotificationState(
      state: state ?? this.state,
      total: total ?? this.total,
      notifications: notifications ?? this.notifications,
      message: message ?? this.message,
    );
  }
}
