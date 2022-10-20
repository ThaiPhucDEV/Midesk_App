import 'dart:convert';
import 'package:midesk/constants.dart';
import 'package:midesk/libs/src/sanity_check.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/network/rest_api.dart';
import 'package:midesk/screen/chat/views/widget/bottom_loader.dart';
import 'package:midesk/service/service_location.dart';
import 'package:midesk/util/preference_utils.dart';

class ChatRepository {
  Future<DataMessage> fetchingChat(int page) async {
    try {
      final _apiDioHttpProvider = DioHttpProvider();
      Map<String, dynamic>? params = {
        "page": '$page',
        "limit": 10,
        "search": "",
        "orderby": "id:DESC",
        "field":
            "id,groupid,name,message,datecreate,phone,tag,email,channel,id_channel,id_page,key_id"
      };

      final response =
          await _apiDioHttpProvider.dioGetRequest('chat', params: params);

      return DataMessage?.fromRawJson(
          response?['data'] == null ? [] : (response['data']));
    } on Exception catch (e) {
      return Future.error(e.toString());
    }
  }
}
