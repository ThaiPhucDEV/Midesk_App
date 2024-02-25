part of 'notification_cubit.dart';

enum StateNotifiCation { init, loading, success, failure, successMarkAsRead, handleByStatusCode }

class NotificationState {
  final StateNotifiCation state;
  final List<dynamic> notifications;
  final String message;
  final int total;
  final bool canLoadmore;
  final int page;
  const NotificationState(
      {this.state = StateNotifiCation.init,
      this.notifications = const [],
      this.total = 0,
      this.page = 1,
      this.canLoadmore = true,
      this.message = ''});

  NotificationState copyWith({
    StateNotifiCation? state,
    List<dynamic>? notifications,
    int? total,
    int? page,
    String? message,
    bool? canLoadmore,
  }) {
    return NotificationState(
      state: state ?? this.state,
      page: page ?? this.page,
      canLoadmore: canLoadmore ?? this.canLoadmore,
      total: total ?? this.total,
      notifications: notifications ?? this.notifications,
      message: message ?? this.message,
    );
  }
}
