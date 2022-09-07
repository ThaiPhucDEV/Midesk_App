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
    Map<String, dynamic>? userMap =
        jsonDecode(PreferenceUtils.getString("profile")!);
    var user = User.fromJson(userMap!);
    String token = user.access_token!;
    final _apiDioHttpProvider = DioHttpProvider();
    var url = apiUrl + 'chat';
    Map<String, dynamic>? params = {
      "page": '$page',
      "limit": 10,
      "search": "",
      "orderby": "id:DESC",
      "field":
          "id,groupid,name,message,datecreate,phone,tag,email,channel,id_channel,id_page,key_id"
    };
    final response =
        await _apiDioHttpProvider.dioGetRequest(url, token, params: params);
    return DataMessage?.fromRawJson(
          response?['data'] == null ? [] : (response['data']));
  }

  //  Future<dynamic> autoCreateTicket(int page) async {

  //   return null;
  //  }
  
}
