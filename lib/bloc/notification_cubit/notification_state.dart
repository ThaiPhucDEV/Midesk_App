part of 'notification_cubit.dart';

enum StateNotifiCation { init, loading, success, failure, successMarkAsRead, handleByStatusCode }

class NotificationState {
  final StateNotifiCation state;
  final List<dynamic> notifications;
  final String message;
  final int total;
  final bool canLoadmore;

  @override
  String toString() {
    return 'NotificationState{state: $state, notifications: $notifications, message: $message, total: $total, canLoadmore: $canLoadmore, isVisibi: $isVisibi, page: $page}';
  }

  final bool isVisibi;
  final int page;
  const NotificationState(
      {this.state = StateNotifiCation.init,
      this.notifications = const [],
      this.total = 0,
      this.page = 1,
      this.isVisibi = false,
      this.canLoadmore = false,
      this.message = ''});

  NotificationState copyWith({
    StateNotifiCation? state,
    List<dynamic>? notifications,
    int? total,
    int? page,
    String? message,
    bool? isVisibi,
    bool? canLoadmore,
  }) {
    return NotificationState(
      state: state ?? this.state,
      isVisibi: isVisibi ?? this.isVisibi,
      page: page ?? this.page,
      canLoadmore: canLoadmore ?? this.canLoadmore,
      total: total ?? this.total,
      notifications: notifications ?? this.notifications,
      message: message ?? this.message,
    );
  }
}
