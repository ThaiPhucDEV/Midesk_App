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

  fetchNotifications({required int id}) async {
    emit(state.copyWith(state: StateNotifiCation.loading));
    await repo.fetchNotifications(id: id).then((value) {
      emit(state.copyWith(
          state: StateNotifiCation.success,
          notifications: value['data'],
          total: value['countUnread'] ?? 0));
    }).onError((TimeOutException error, stackTrace) {
      emit(state.copyWith(
          state: StateNotifiCation.failure,
          message: AppString.textInternetFail));
    }).onError((AppException error, stackTrace) {
      if (error.errorCode == 429) {
        emit(state.copyWith(
            state: StateNotifiCation.failure,
            message:
                'Too many request to Server\t' + error.errorCode.toString()));
      }
      if (error.errorCode == 404) {
        emit(state.copyWith(
            state: StateNotifiCation.failure,
            message: 'Page Not Found\t' + error.errorCode.toString()));
      } else {
        print(error.errorCode.toString());
        emit(state.copyWith(
            state: StateNotifiCation.failure,
            message: 'messenger from server:\t' + error.message));
      }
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
