import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:midesk/model/home/notification/notification.dart';
import 'package:midesk/network/app_exception.dart';
import 'package:midesk/respository/nofitication_repository.dart';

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
    }).onError((TimeOutException e, stackTrace) {
      emit(state.copyWith(
          state: StateNotifiCation.failure, message: e.toString()));
    }).onError((AppException error, stackTrace) {
      if (error.errorCode == 429) {
        emit(state.copyWith(
            state: StateNotifiCation.failure,
            message: 'Quá nhiều request gửi đến Server\t' +
                error.errorCode.toString()));
      } else {
        emit(state.copyWith(
            state: StateNotifiCation.failure,
            message: '404 Page Not Found\t' + error.errorCode.toString()));
      }
    }).onError((error, stackTrace) {
      emit(state.copyWith(
          state: StateNotifiCation.failure, message: error.toString()));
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
