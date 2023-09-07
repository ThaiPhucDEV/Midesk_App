import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:isar/isar.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/respository/chat_respository.dart';
import 'package:midesk/service/isar_service/isar_service.dart';
import 'package:midesk/service/socket/socket_service_chat.dart';
import '../../utils/app_string.dart';
import 'chat_state.dart';

class ChatCubit extends Cubit<ChatState> {
  late SocketChat socket = SocketChat();
  ChatCubit(this.socket) : super(ChatState()) {
    socket.connect();
    socket.listenMessages((messages) {
      // fetchChats(refresh: false, index: state.index);
      // if (state.status == StateStatus.loaded) {
      //   var msg = state.chats.toList();

      //   msg.removeWhere((element) {
      //     print('key msg' + element.id_key);
      //     print('key mess' + messages.first.id_key);
      //     print('---------------------');
      //     return element.id_key == messages.first.id_key;
      //   });
      //   msg.insertAll(0, messages);
      //   emit(state.copyWith(status: StateStatus.loaded, chats: msg));
      // } // handle logic refresh id chat
    });
  }

  void loadMoreChats() async {
    emit(state.copyWith(canLoadmore: true));
    if (state.canLoadmore == false) {
      return;
    }
    emit(state.copyWith(page: state.page + 1));
    print('pageToInt ${state.page}');
    await ChatRepository()
        .fetchChat(
      page: state.page,
      index: state.index,
    )
        .then((value) async {
      List<ChatMessage> data = value['data']['data'] != null
          ? (value['data']['data'] as List)
              .map((e) => ChatMessage.fromRawJson(e))
              .toList()
          : [];

      int lengthTotal = value['data']['total'];
      int lengthTo = (value['data']['to']) != null
          ? value['data']['to']
          : value['data']['total'];
      emit(state.copyWith(
          status: StateStatus.loaded,
          chats: [...state.chats, ...data],
          canLoadmore: true,
          page: state.page));

      if (lengthTo == lengthTotal) {
        emit(state.copyWith(canLoadmore: false));
      } else {
        emit(state.copyWith(canLoadmore: true));
      }
    }).onError((String error, stackTrace) {
      emit(state.copyWith(status: StateStatus.failure, mess: error));
    });
  }

  changeIndex(int index) {
    emit(state.copyWith(index: index));
    print('index ${state.index}');
  }

  Future fetchChatLocal() async {
    IsarService isars = IsarService<List<ChatMessage>>();
    await isars.openDB();
    var newData = await isars.getAllChat();
    emit(state.copyWith(chats: newData, status: StateStatus.loaded));
  }

  Future fetchChats(
      {bool refresh = false, int index = 0, bool shadow = false}) async {
    int page = 1;
    emit(state.copyWith(page: 1));
    var oldChats = <ChatMessage>[];
    if (refresh == true) {
      emit(state.copyWith(
          status: StateStatus.loading, page: page, chats: oldChats));
    }
    if (shadow == true) {
      emit(state.copyWith(status: StateStatus.loadingShadow));
    }
    ChatRepository().fetchChat(page: page, index: index).then((response) async {
      // emit(state.copyWith(status: StateStatus.loadingShadow));

      // state.timestamp = response['lasted_timestamp'];
      // print('this is timestamp===> ${state.timestamp}');
      var newData = response['data']['data'] != null
          ? (response['data']['data'] as List)
              .map((e) => ChatMessage.fromRawJson(e))
              .toList()
          : (response['data']['data']);
      int total = response['data']['total'];
      int to = (response['data']['to']) != null
          ? response['data']['to']
          : response['data']['total'];
      if (to == total) {
        emit(state.copyWith(canLoadmore: false));
      } else {
        emit(state.copyWith(canLoadmore: true));
      }
      emit(state.copyWith(chats: newData, status: StateStatus.loaded));
      // var isars = IsarService();
      // await isars.openDB().then((value) async {
      //   final old = await value.timeStampChats.where().findFirst();
      //   if (old == null) {
      //     var data2 = TimeStampChat.fromRawJson(response);
      //     print("OLD DATA NULL");
      //     IsarService().saveTimeStampChat(data2);
      //     print('data2 $data2');
      //     emit(state.copyWith(chats: newData, status: StateStatus.loaded));
      //   } else {
      //     var dataOld = await isars.getTimeStampChat();
      //     int dataNew = state.timestamp;
      //     if (dataOld != null && dataOld.timestamp == dataNew) {
      //       print(" dataOld.timestamp == dataNew ${dataOld}  ");
      //       fetchChatLocal();
      //       // var aa = dataOld.timestamp;
      //       // int dataNew = state.timestamp;
      //       // if (aa == dataNew) {
      //       //   // var data2 = TimeStampChat.fromRawJson(response);
      //       //   // IsarService().saveTimeStampChat(data2);
      //       //   print("11 va 22 ${dataOld}${dataNew}");
      //     } else if (dataOld?.timestamp != dataNew) {
      //       var data2 = TimeStampChat.fromRawJson(response);
      //       IsarService().saveTimeStampChat(data2);
      //       var data = IsarService().getTimeStampChat();
      //       print(" dataOld.timestamp != dataNew ${data}");
      //       emit(state.copyWith(chats: newData, status: StateStatus.loaded));
      //     }
      //   }
      // });
    }).onError((String error, stackTrace) {
      emit(state.copyWith(status: StateStatus.failure, mess: error));
    });
  }

  Future searchContactsCubit({required String data}) async {
    emit(state.copyWith(status: StateStatus.loading));

    ChatRepository()
        .fetchChat(dataSearch: data, index: state.index)
        .then((newsChat) {
      List<ChatMessage> data = newsChat['data']['data'] != null
          ? (newsChat['data']['data'] as List)
              .map((e) => ChatMessage.fromRawJson(e))
              .toList()
          : [];

      int lengthTo = (newsChat['data']['to']) != null
          ? newsChat['data']['to']
          : newsChat['data']['total'];
      int lengthTotal = newsChat['data']['total'];

      if (lengthTo == lengthTotal) {
        emit(state.copyWith(canLoadmore: false));
      } else {
        emit(state.copyWith(canLoadmore: true));
      }
      if (data.isEmpty || data == []) {
        emit(state.copyWith(
            status: StateStatus.searchFailure,
            mess: AppString.textSearchFailNameContact,
            canLoadmore: false));
      }
      emit(
        state.copyWith(
            status: StateStatus.loaded, chats: data, page: state.page),
      );
    }).onError((String error, stackTrace) {
      emit(state.copyWith(
          status: StateStatus.searchFailure,
          mess: AppString.textSearchFailNameContact,
          canLoadmore: false));
    });
  }
}
