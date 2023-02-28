import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:midesk/respository/chat_respository.dart';

import '../../../model/chat/MessageDetail.dart';

part 'chat_page_state.dart';

class ChatPageCubit extends Cubit<ChatPageState> {
  final ChatRepository _chatPageRepository;
  ChatPageCubit(this._chatPageRepository) : super(ChatPageInitial());
  int page = 1;
  int limit = 20;
  Future fetchData({required int id, bool refresh = false}) async {
    // if (refresh == true) {
    //   emit(ChatPageLoading(isFirstFetch: page == 1));
    // }
    emit(ChatPageLoading(isFirstFetch: page == 1));

    await _chatPageRepository.fetchingMessage(page, limit, id)!.then((value) {
      page++;
      if (value != null) {
        Future.delayed(const Duration(milliseconds: 100), () {
          emit(ChatPageLoaded(value.data));
        });
      } else {
        emit(ChatPageLoadError(mess: 'Error Data'));
      }
      print('data detail');
      print(value.toJson());
    }).onError((error, stackTrace) {
      print(stackTrace);
      emit(ChatPageLoadError(mess: 'Error Data'));
    });
  }
}


// import 'dart:async';

// import 'package:bloc/bloc.dart';
// import 'package:equatable/equatable.dart';
// import 'package:flutter/foundation.dart';
// import 'package:midesk/model/chat/ChatMessage.dart';
// import 'package:midesk/respository/chat_respository.dart';

// import '../../../model/chat/Message.dart';

// part 'chat_page_state.dart';

// class ChatPageCubit extends Cubit<ChatPageState> {
//   final ChatRepository _chatPageRepository;
//   final ChatMessage _chatMessage;
//   ChatPageCubit(this._chatPageRepository, this._chatMessage) : super(ChatPageInitial());

//   int page = 1;
//   int limit = 10;


//   void load() async {
//     if (state is ChatPageLoading) return;

//     final currentState = state;

//     var oldChats = <Message>[];
//     if (currentState is ChatPageLoaded) {
//       oldChats = currentState.chatsMessage;
//     }

//     emit(ChatPageLoading(oldChats, isFirstFetch: page == 1));

//     try {
//       ChatRepository().fetchingMessage(page, limit, _chatMessage.id)?.then((newMessage) {
//         page++;
//         print("=============================================");
//         print(page);
//         final chatsMessage = (state as ChatPageLoading).oldChatMessage;
//         chatsMessage.addAll(newMessage.data.responseDataMessage!.data);
//         emit(ChatPageLoaded(chatsMessage));
//       });
//     } catch (e) {
//       print("Loading Failure + $e");
//        emit(ChatPageFailure());
//     }
//   }
// }