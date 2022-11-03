import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:midesk/respository/chat_respository.dart';

import '../../../model/chat/Message.dart';

part 'chat_page_state.dart';

class ChatPageCubit extends Cubit<ChatPageState> {
  final ChatRepository _chatPageRepository;
  ChatPageCubit(this._chatPageRepository) : super(ChatPageInitial());

  fetchData({required int id, bool refresh = false}) async {
    const page = 1;
    const limit = 20;
    if (refresh == true) {
      emit(ChatPageLoading());
    }
    emit(ChatPageLoading());
    await _chatPageRepository.fetchingMessage(page, limit, id)!.then((value) {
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