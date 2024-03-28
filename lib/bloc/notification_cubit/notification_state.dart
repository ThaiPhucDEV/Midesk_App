part of 'notification_cubit.dart';

enum StateNotifiCation { init, loading, success, noInternet, failure, successMarkAsRead, handleByStatusCode }

class NotificationState extends Equatable {
  final StateNotifiCation state;
  final List<DataNotification> notifications;
  final String message;
  final int total;
  final bool canLoadmore;
  final bool isVisibi;
  final int page;

  @override
  String toString() {
    return 'NotificationState{state: $state, notifications: $notifications, message: $message, total: $total, canLoadmore: $canLoadmore, isVisibi: $isVisibi, page: $page}';
  }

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
    List<DataNotification>? notifications,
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

  @override
  // TODO: implement props
  List<Object?> get props => [
        state,
        isVisibi,
        page,
        canLoadmore,
        total,
        notifications,
        message,
      ];
}
