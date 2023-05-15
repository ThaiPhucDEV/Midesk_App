import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:midesk/model/home/notification/notification.dart';
import 'package:midesk/network/app_exception.dart';
import 'package:midesk/respository/nofitication_repository.dart';

import '../../utils/app_string.dart';

part 'notification_state.dart';

class NotificationCubit extends Cubit<NotificationState> {
  NotificationCubit(this.repo) : super(const NotificationState());
  NotificationRepo repo;

  fetchNotifications({required int id, bool refresh = false}) async {
    if (refresh == true) {
      emit(state.copyWith(state: StateNotifiCation.loading));
    }
    await repo.fetchNotifications(id: id).then((value) {
      var lengthTo = value['to'] ?? 0;
      int lengthTotal = value['total'] ?? 0;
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

//loadmore
  loadMoreNotifications({required int id}) async {
    emit(state.copyWith(canLoadmore: true));
    if (state.canLoadmore == false) {
      return;
    }
    emit(state.copyWith(
      page: state.page + 1,
    ));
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

  Future maskReadAllCubit({required int id}) async {
    await repo.maskReadAllRepo(id: id);
    var data = await repo.fetchNotifications(id: id);
    emit(state.copyWith(
        state: StateNotifiCation.success,
        notifications: data['data'],
        total: data['countUnread'] ?? 0));
  }

  Future maskReadCubit({required int id, required int idNoti}) async {
    await repo.maskReadRepo(idUser: id, idNoti: idNoti);
    // emit(state.copyWith(state: StateNotifiCation.loaded));
  }
}
