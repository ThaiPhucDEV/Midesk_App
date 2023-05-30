import 'package:bloc/bloc.dart';
import 'package:midesk/respository/nofitication_repository.dart';
import 'package:midesk/service/socket/socket_service_chat.dart';

part 'notification_state.dart';

class NotificationCubit extends Cubit<NotificationState> {
  NotificationCubit(this.repo, this.socketChat)
      : super(const NotificationState());
  NotificationRepo repo;
  final SocketChat? socketChat;

  fetchNotifications({required int id, bool refresh = false}) async {
    if (refresh == true) {
      emit(state.copyWith(state: StateNotifiCation.loading));
    }
    await repo.fetchNotifications(id: id).then((value) {
      var lengthTo = value['to'] ?? 0;
      int lengthTotal = value['total'] ?? 0;
      print('value from api' + value.toString());
      if (lengthTo == lengthTotal) {
        emit(state.copyWith(canLoadmore: false));
      } else {
        emit(state.copyWith(canLoadmore: true));
      }
      emit(state.copyWith(
          state: StateNotifiCation.success,
          notifications: value['data'],
          total: value['countUnread'] ?? 0));
    }).onError((String error, stackTrace) {
      emit(state.copyWith(state: StateNotifiCation.failure, message: error));
    });
  }

  initSocketChat() {
    socketChat?.connect();
    socketChat?.handleNotification((data) {
      print("data.toString()");
      print(data.toString());
      emit(state.copyWith(
          state: StateNotifiCation.success, total: state.total + 1));
    });
  }

  initTotal() {
    emit(state.copyWith(total: 0));
  }

//loadmore
  loadMoreNotifications({required int id}) async {
    emit(state.copyWith(canLoadmore: true));
    if (state.canLoadmore == false) return;
    emit(state.copyWith(page: state.page + 1));

    await repo.fetchNotifications(id: id, page: state.page).then((value) {
      int lengthTotal = value['total'];
      int lengthTo = value['to'];
      emit(state.copyWith(
          canLoadmore: true,
          state: StateNotifiCation.success,
          notifications: [...state.notifications, ...value['data']],
          page: state.page,
          total: value['countUnread'] ?? 0));
      if (lengthTo == lengthTotal) {
        emit(state.copyWith(canLoadmore: false));
      } else {
        emit(state.copyWith(canLoadmore: true));
      }
    }).onError((String error, stackTrace) {
      emit(state.copyWith(state: StateNotifiCation.failure, message: error));
    });
  }

  fetchNotificationAfterBack({required int id}) async {
    var data = await repo.fetchNotifications(id: id);
    emit(state.copyWith(
        state: StateNotifiCation.success,
        notifications: data['data'],
        total: data['countUnread'] ?? 0));
  }

  // Future maskReadAllCubit({required int id}) async {
  //   emit(state.copyWith(state: StateNotifiCation.successMarkAsRead));
  //   var oldData = state.notifications;
  //   for (var item in oldData) {
  //     if (item['hasView'] == false) {
  //       item['hasView'] = true;
  //     }
  //   }
  //   emit(state.copyWith(state: StateNotifiCation.success));
  //   await repo.maskReadAllRepo(id: id);
  //   emit(state.copyWith(state: StateNotifiCation.success));
  //   // var data = await repo.fetchNotifications(id: id);
  //   // emit(state.copyWith(
  //   //     state: StateNotifiCation.success,
  //   //     notifications: data['data'],
  //   //     total: data['countUnread'] ?? 0));
  // }

   Future maskReadAllCubit({required int id}) async {
    emit(state.copyWith(state: StateNotifiCation.successMarkAsRead));
    var oldData = state.notifications;
    for (var item in oldData) {
      if (item['hasView'] == false) {
        item['hasView'] = true;
      }
    }
    emit(state.copyWith(state: StateNotifiCation.success));
    await repo.maskReadAllRepo(id: id);
    emit(state.copyWith(state: StateNotifiCation.success));
    // var data = await repo.fetchNotifications(id: id);
    // emit(state.copyWith(
    //     state: StateNotifiCation.success,
    //     notifications: data['data'],
    //     total: data['countUnread'] ?? 0));
  }

  Future maskReadCubit({required int id, required int idNoti}) async {
    await repo.maskReadRepo(idUser: id, idNoti: idNoti);
    // emit(state.copyWith(state: StateNotifiCation.loaded));
  }
}
