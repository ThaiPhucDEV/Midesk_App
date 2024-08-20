import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:midesk/main.dart';
import 'package:midesk/network/app_exception.dart';
import 'package:midesk/respository/nofitication_repository.dart';
import 'package:midesk/service/status_network/network_service.dart';
import 'package:midesk/service/socket/socket_service_chat.dart';
import 'package:rxdart/rxdart.dart';

import '../../model/home/notification/notification.dart';
import '../../screen/home_screen/home_screen.dart';

part 'notification_state.dart';

class NotificationCubit extends Cubit<NotificationState> {
  bool firstRefresh = false;
  NotificationCubit(this.repo, this.socketChat) : super(const NotificationState());
  NotificationRepo repo;
  final SocketChat socketChat;
  static int unRead = 0;

  //get list notification
  Future<void> fetchNotifications({required int id, bool refresh = false}) async {
    try {
      if (firstRefresh == false) {
        emit(state.copyWith(state: StateNotifiCation.loading, notifications: []));
        firstRefresh = true;
      }
      emit(state.copyWith(page: 1));
      if (refresh == true) {
        emit(state.copyWith(state: StateNotifiCation.loading));
      }
      await repo.fetchNotifications(id: id, page: 1).then((value) {
        var lengthTo = value['to'] ?? 0;
        int lengthTotal = value['total'] ?? 0;
        if (lengthTo == lengthTotal) {
          emit(state.copyWith(state: StateNotifiCation.success, canLoadmore: false));
        } else {
          emit(state.copyWith(state: StateNotifiCation.success, canLoadmore: true));
        }
        List<DataNotification> newData = (value['data'] as List).map((e) => DataNotification.fromJson(e)).toList();

        emit(state.copyWith(state: StateNotifiCation.success, notifications: newData, countUnread: value['countUnread'] as int));
      }).onError((String error, stackTrace) {
        emit(state.copyWith(state: StateNotifiCation.failure, message: error));
      });
    } on AppException catch (e) {
      tryCatchError(e);
    }
  }

//close,open dialog
  void dismissDialog() {
    emit(state.copyWith(isVisibi: false, state: StateNotifiCation.success));
  }

//try catch error
  void tryCatchError(AppException e) {
    bool showError = true;
    if (e is TimeOutException) {
      emit(state.copyWith(state: StateNotifiCation.handleByStatusCode, message: 'TimeOutException', isVisibi: showError));
    } else if (e is NoInternet) {
      emit(state.copyWith(state: StateNotifiCation.noInternet, message: 'NoInternet', isVisibi: showError));
    } else if (e is PageNotFoundException) {
      emit(state.copyWith(state: StateNotifiCation.handleByStatusCode, message: 'PageNotFoundException', isVisibi: showError));
    } else if (e is ManyRequestException) {
      emit(state.copyWith(state: StateNotifiCation.handleByStatusCode, message: 'ManyRequestException', isVisibi: showError));
    } else if (e is UnauthorisedException) {
      emit(state.copyWith(state: StateNotifiCation.handleByStatusCode, message: 'UnauthorisedException', isVisibi: showError));
    } else if (e is BadRequestException) {
      emit(state.copyWith(state: StateNotifiCation.handleByStatusCode, message: 'BadRequestException', isVisibi: showError));
    }
  }

//init socket
  initSocket() async {
    // socketChat.connect();
  }

//loadmore notification
  loadMoreNotifications({required int id}) async {
    emit(state.copyWith(canLoadmore: true));
    if (state.canLoadmore == false) return;
    emit(state.copyWith(page: state.page + 1));

    await repo.fetchNotifications(id: id, page: state.page).then((value) {
      int lengthTotal = value['total'];
      int lengthTo = value['to'] ?? value['total'];

      List<DataNotification> newData = (value['data'] as List).map((e) => DataNotification.fromJson(e)).toList();

      emit(state.copyWith(
          canLoadmore: true,
          state: StateNotifiCation.success,
          notifications: [...state.notifications, ...newData], //  notifications: [...state.notifications, ...value['data']],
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

// handle action mask all read
  Future maskReadAllCubit({required int id}) async {
    if (MyApp.network == NetworkStatus.connect) {
      emit(state.copyWith(state: StateNotifiCation.successMarkAsRead));
      var oldData = state.notifications;
      for (var item in oldData) {
        if (item.hasView == false) {
          item.copyWith(hasView: true);
        }
      }
      emit(state.copyWith(state: StateNotifiCation.success));
      await repo.maskReadAllRepo(id: id);
      await fetchNotifications(id: id);
      // List<DataNotification> newData = (data['data'] as List).map((e) => DataNotification.fromJson(e)).toList();

      // emit(state.copyWith(state: StateNotifiCation.success, notifications: newData, total: data['countUnread'] ?? 0));
    } else {
      emit(state.copyWith(state: StateNotifiCation.success));
      emit(state.copyWith(state: StateNotifiCation.noInternet, message: "NoInternet"));
    }
  }

// mask read for 1 item
  Future maskReadCubit({required int id, required int idNoti}) async {
    var a = await repo.maskReadRepo(idUser: id, idNoti: idNoti);
    print("a.toString()" + a.toString());

    // emit(state.copyWith(state: StateNotifiCation.loaded));
  }
}
