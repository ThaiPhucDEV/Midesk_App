part of 'notification_cubit.dart';

enum StateNotifiCation { init, loading, loaded, failure }

class NotificationState {
  final StateNotifiCation state;
  final Notification notifications;
  final String message;

  const NotificationState(
      {this.state = StateNotifiCation.init,
      this.notifications = const Notification.emprty(),
      this.message = ''});

  NotificationState copyWith({
    StateNotifiCation? state,
    Notification? notifications,
    String? message,
  }) {
    return NotificationState(
      state: state ?? this.state,
      notifications: notifications ?? this.notifications,
      message: message ?? this.message,
    );
  }
}
