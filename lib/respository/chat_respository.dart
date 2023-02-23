import 'dart:convert';
import 'package:midesk/constants.dart';
import 'package:midesk/libs/src/sanity_check.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/model/chat/MessageDetail.dart';
import 'package:midesk/model/chat/QuickChat.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/network/rest_api.dart';
import 'package:midesk/screen/chat/views/widget/bottom_loader.dart';
import 'package:midesk/service/service_location.dart';
import 'package:midesk/utils/preference_utils.dart';

class ChatRepository {
  Future<DataMessage> fetchingChat(int page, {String? searched = ""}) async {
    final apiDioHttpProvider = DioHttpProvider();
    Map<String, dynamic>? params = {
      "page": '$page',
      "limit": 10,
      "search": "name<like>$searched",
      "orderby": "id:DESC",
    };

    final response =
        await apiDioHttpProvider.dioGetRequest('chat', params: params);
    return DataMessage?.fromRawJson(
        response?['data'] == null ? [] : (response['data']));
  }

  Future<ResponseMessage>? fetchingMessage(
      int? page, int? limit, int? id) async {
    final apiDioHttpProvider = DioHttpProvider();

    var url = 'chat/chatdetail/$id?';
    Map<String, dynamic>? params = {
      "page": '$page',
      "limit": '$limit',
      "search": "",
      "order_by": "datecreate:desc,id:asc",
      // "fields":
      //     "social_message.id,social_message.groupid,social_message.channel,social_message.datecreate,social_message.type,social_message.chat_id,social_message.message,social_message.reply,social_message.name,social_message.item,social_message.status,social_message.url"
    };
    print(params);
    try {
      var response =
          await apiDioHttpProvider.dioGetRequest(url, params: params);
      return ResponseMessage.fromJson(response);
    } catch (e) {
      return Future.error(e);
    }
  }

  Future<QuickChat>? fetchQuickChat(int? page, int? limit) async {
    final _apiDioHttpProvider = DioHttpProvider();

    var url = 'quickchat?';
    Map<String, dynamic>? params = {
      "page": '1',
      "limit": '20',
      "order_by": "datecreate:desc,id:asc",
    };

    try {
      var response =
          await _apiDioHttpProvider.dioGetRequest(url, params: params);
      return QuickChat.fromRawJson(response['data']);
    } catch (e) {
      return Future.error(e);
    }
  }
}
