import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:midesk/model/home/notification/notification.dart';
import 'package:midesk/respository/nofitication_repository.dart';

part 'notification_state.dart';

class NotificationCubit extends Cubit<NotificationState> {
  NotificationCubit(this.repo) : super(NotificationState());
  NotificationRepo repo;

  fechNotifications({required int id}) async {
    emit(state.copyWith(state: StateNotifiCation.loading));
    var data = await repo.fetchNotifications(id: id);
    print('------data');
    print(data.toString());
    emit(state.copyWith(state: StateNotifiCation.loaded, notifications: data));
  }

  fechNotifiAfterBack({required int id}) async {
    var data = await repo.fetchNotifications(id: id);
    print('------data');
    print(data.toString());
    emit(state.copyWith(state: StateNotifiCation.loaded, notifications: data));
  }

  Future maskReallAllCubit({required int id}) async {
    await repo.maskRealAllRepo(id: id);
    var data = await repo.fetchNotifications(id: id);
    emit(state.copyWith(state: StateNotifiCation.loaded, notifications: data));
  }

  Future maskRealCubit({required int id, required int idNoti}) async {
    return await repo.maskRealRepo(idUser: id, idNoti: idNoti);
  }
}
