import 'dart:async';
import 'dart:convert';
import 'package:midesk/constants.dart';
import 'package:midesk/libs/src/sanity_check.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/model/chat/MessageDetail.dart';
import 'package:midesk/model/chat/QuickChat.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/network/app_exception.dart';
import 'package:midesk/network/constants_base.dart';
import 'package:midesk/network/rest_api.dart';
import 'package:midesk/screen/chat/views/widget/bottom_loader.dart';
import 'package:midesk/service/service_location.dart';
import 'package:midesk/utils/preference_utils.dart';

import '../utils/app_string.dart';

class ChatRepository {
  Future fetchChat({int page = 1, String? searched = ""}) async {
    try {
      final apiDioHttpProvider = DioHttpProvider();
      Map<String, dynamic>? params = {
        "page": '$page',
        "limit": 10,
        "search": "name<like>$searched",
        "orderby": "id:DESC",
      };
      final response =
          await apiDioHttpProvider.dioGetRequest(ConstantBase.getAllChat, params: params);
      return response;
    } on TimeOutException catch (e) {
      return Future.error(AppString.textInternetFail);
    } on PageNotFoundException catch (e) {
      return Future.error('Page not found');
    } on ManyRequestException catch (e) {
      return Future.error('Many requester to Server');
    } on BadRequestException catch (e) {
      return Future.error("Bad Request");
    } on NoPermissionException catch (e) {
      return Future.error("You dont't have access");
    }
  }

  Future<ResponseMessage>? fetchingMessage(
      int? page, int? limit, int? id) async {
    final apiDioHttpProvider = DioHttpProvider();

    try {
      var url = 'chat/chatdetail/$id?';
      Map<String, dynamic>? params = {
        "page": '1',
        "limit": '30',
      };
      print(params);
      var response =
          await apiDioHttpProvider.dioGetRequest('${ConstantBase.getMessageDetail}$id', params: params);
      return ResponseMessage.fromJson(response);
    } on TimeoutException catch (e) {
      return Future.error(AppString.textInternetFail);
    } on BadRequestException catch (e) {
      return Future.error('Page not found');
    } on PageNotFoundException catch (e) {
      return Future.error(AppString.textSearchFailNameContact);
    } on SyntaxRequestException catch (e) {
      return Future.error('Check character!');
    } on UnauthorisedException catch (e) {
      return Future.error(e.toString());
    }
  }

  Future<QuickChat>? fetchQuickChat(int? page, int? limit) async {
    final _apiDioHttpProvider = DioHttpProvider();

    var url = 'v3/quickchat?';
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
