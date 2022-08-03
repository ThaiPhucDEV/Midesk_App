import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:midesk/libs/droppable.dart';
import 'package:midesk/model/chat/Chat.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/model/home/ticket/Contact.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/network/api_provider/api_provider.dart';
import 'package:midesk/network/rest_api.dart';
import 'package:midesk/util/preference_utils.dart';
import 'package:stream_transform/stream_transform.dart';
import 'dart:async';
import 'dart:convert';
part 'chat_event.dart';
part 'chat_state.dart';

const _postLimit = 20;
const throttleDuration = Duration(milliseconds: 100);

EventTransformer<E> throttleDroppable<E>(Duration duration) {
  return (events, mapper) {
    return droppable<E>().call(events.throttle(duration), mapper);
  };
}

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  ChatBloc() : super(const ChatState()) {
    on<onLoadingChat>(
      onLoading,
      transformer: throttleDroppable(throttleDuration),
    );
  }

  void onLoading(onLoadingChat event, Emitter<ChatState> emit) async {
    if (state.hasReachedMax) return;
    try {
      if (state.status == ChatStatus.initial) {
        var posts = await _fetchingChat();
        return emit(state.copyWith(
          status: ChatStatus.success,
          chats: posts,
          hasReachedMax: false,
        ));
      }
      
      final posts = await _fetchingChat(state.chats.current_page + 1);
      if(posts.data.isEmpty){
        emit(state.copyWith(hasReachedMax: true));
      }else{
        state.chats.data = posts.data;
        emit(
              state.copyWith(
                status: ChatStatus.success,
                chats: state.chats.copyWith(data: List.of(state.chats.data)),
                hasReachedMax: false,
              ),
            );
      }
    } catch (_) {
      print("----------------------------------------");
      print(_);
      emit(state.copyWith(status: ChatStatus.failure));
    }
  }

  Future<DataMessage> _fetchingChat([int startIndex = 1]) async {
    Map<String, dynamic>? userMap =
        jsonDecode(PreferenceUtils.getString("profile")!);
    var user = User.fromJson(userMap!);
    String token = user.access_token!;
    print(token);
    final _apiDioHttpProvider = DioHttpProvider();
    var url = 'https://api-dev2021.midesk.vn/api/v3/chat';
    Map<String, dynamic>? params = {
      "page": '$startIndex',
      "limit": 10,
      "search": "",
      "orderby": "id:DESC",
      "field":
          "id,groupid,name,message,datecreate,phone,tag,email,channel,id_channel,id_page,key_id"
    };
    var response = await _apiDioHttpProvider.dioGetRequest(url, token,params: params);
    return DataMessage.fromRawJson(response['data']);
  }
}
