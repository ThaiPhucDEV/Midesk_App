import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:midesk/model/chat/MessageDetail.dart';
import 'package:midesk/model/chat/QuickChat.dart';
import 'package:midesk/model/user/user_locator.dart';
import 'package:midesk/network/app_exception.dart';
import 'package:midesk/network/constants_base.dart';
import 'package:midesk/network/rest_api.dart';
import 'package:mime/mime.dart';

import '../bloc/chat_bloc/chat_cubit.dart';
import '../model/chat/ChatMessage.dart';
import '../model/home/ticket/ticket/tags.dart';
import '../service/service_singleton.dart';
import '../utils/app_string.dart';

class ChatRepository {
  final apiDioHttpProvider = locator<DioHttpProvider>();

  ///-Get Tags
  Future fetchParamsDynamic() async {
    // var param = {'order_by': 'id:asc,groupid:desc', 'search': 'type<like>chat'};
    try {
      return await apiDioHttpProvider
          .dioGetRequest(ConstantBase.fetchParamsDynamic);
    } on AppException catch (e) {
      return Future.error(e.toString());
    }
  }

  addToParamsIfNotEmpty(Map<String, dynamic> params, String key, String value) {
    if (value != '') {
      return params[key] = value;
    }
  }

  Future<dynamic> fetchChat(
      {int offset = 0,
      String? dataSearch = "",
      int indexFacebook = 0,
      int dateLoamore = 0,
      bool? isLoadmore,
      bool enableFilter = false,
      String startDate = '',
      String endDate = '',
      required PageChat pageChat,
      List<List<String>>? filterAdvanced}) async {
    try {
      print('filterAdvancedd $filterAdvanced');
      Map<String, dynamic>? finalParams = {};
      Map<String, dynamic> params = {
        "page": 1,
        "search": "name<like>$dataSearch",
        if (isLoadmore ?? false) "date": dateLoamore,
      };

      if (enableFilter) {
        String queryChannel = '';
        String queryOption = '';
        String queryAssign = '';
        String queryFanpage = '';
        String queryTag = '';
        if (filterAdvanced != null) {
          queryChannel = filterAdvanced[0].join(',');
          queryOption = filterAdvanced[1].join(',');
          queryAssign = filterAdvanced[2].join(',');
          queryFanpage = filterAdvanced[3].join(',');
          queryTag = filterAdvanced[4].join(',');

          addToParamsIfNotEmpty(params, 'channel', queryChannel);
          addToParamsIfNotEmpty(params, 'option', queryOption);
          addToParamsIfNotEmpty(params, 'assign', queryAssign);
          addToParamsIfNotEmpty(params, 'fanpage', queryFanpage);
          addToParamsIfNotEmpty(params, 'tag', queryTag);
          if (startDate != "" || startDate.isNotEmpty) {
            params['start_date'] = startDate;
          }
          if (endDate != '' || endDate.isNotEmpty) {
            params['end_date'] = endDate;
          }
        }
        // if (queryChannel != '') {
        //   params['chanel'] = queryChannel;
        // }
        // if (queryOption != '') {
        //   params['option'] = queryOption;
        // }
        // if (queryAssign != '') {
        //   params['assign'] = queryAssign;
        // }
        // if (queryFanpage != '') {
        //   params['fanpage'] = queryFanpage;
        // }
        // if (queryTag != '') {
        //   params['tag'] = queryTag;
        // }
      }
      if (dataSearch!.isEmpty) {
        if (pageChat == PageChat.allChat) {
          if (!enableFilter) {
            params.addAll({"type": "inbox", "option": "no_closed"});
          }
          finalParams = params;
          log('final params $finalParams');
        } else if (pageChat == PageChat.facebook) {
          if (indexFacebook == 0) {
            if (!enableFilter) {
              params.addAll({
                "type": "inbox",
                'channel': 'facebook',
                'option': 'no_closed',
                "offset": offset
              });
            }
          } else if (indexFacebook == 1) {
            if (!enableFilter) {
              params.addAll(
                  {"type": "comment", 'option': 'no_closed', "offset": offset});
            }
          }
          finalParams = params;
        } else if (pageChat == PageChat.liveChat) {
          if (!enableFilter) {
            params.addAll({
              // "search": "name<like>$dataSearch",
              'option': 'no_closed', "type": "live_chat", "offset": offset
            });
          }
          finalParams = params;
        } else if (pageChat == PageChat.zaloChat) {
          if (!enableFilter) {
            params.addAll({
              // "search": "name<like>$dataSearch",
              'option': 'no_closed', "channel": "zalo", "offset": offset
            });
          }
          finalParams = params;
        } else if (pageChat == PageChat.solvedChat) {
          if (!enableFilter) {
            params.addAll({
              "type": "history",
              // "search": "name<like>$dataSearch",
              "offset": offset
            });
          }
          finalParams = params;
        }
      } else {
        finalParams = params;
      }
      final response = await apiDioHttpProvider
          .dioGetRequest(ConstantBase.getAllChat, params: finalParams);
      // await apiDioHttpProvider.dioGetRequest(isUrl == true ? ConstantBase.getAllChat : 'v3/comment', params: paramss);
      log('data fetchChat ------------');
      return response;
    } catch (e) {
      return Future.error(e);
    }
    // on TimeOutException {
    //   return Future.error(AppString.textInternetFail);
    // } on PageNotFoundException {
    //   return Future.error('Page not found');
    // } on ManyRequestException {
    //   return Future.error('Many requester to Server');
    // } on BadRequestException {
    //   return Future.error("Bad Request");
    // } on NoPermissionException {
    //   return Future.error("You don't have access");
    // }
  }

  ///-Get Tags
  Future fetchTags() async {
    var param = {'order_by': 'id:asc,groupid:desc', 'search': 'type<like>chat'};
    try {
      return await apiDioHttpProvider.dioGetRequest(ConstantBase.fetchTags,
          params: param);
    } on AppException catch (e) {
      return Future.error(e.toString());
    }
  }

  ///-add Tags
  Future addRemoveTagToChat(
      {required int idTag, required int idChat, bool remove = false}) async {
    var param = {
      'tag': {remove ? 'delete' : 'new': '$idTag'}
    };

    try {
      return await apiDioHttpProvider.dioPutRequest('v3/chat/$idChat',
          params: param);
    } on AppException catch (e) {
      return Future.error(e.toString());
    }
  }

  Future fetchingMessage(int page, String? id, String? typeChat,
      {String? channel}) async {
    try {
      Map<String, dynamic> params = {};
      String url = 'v2/chat/getContentDetail';
      if (typeChat == 'comment') {
        params = {
          "type": 'fb_comment',
          "offset": 0,
          'limit': 10,
          'id_key': id,
        };
      } else if (typeChat == 'liveChat' && channel == 'chat' ||
          typeChat == 'inbox' && channel == 'chat') {
        params = {
          "visitor_jid": '$id',
          "offset": 0,
          'limit': 10,
          'type': 'live_chat',
        };
      } else if (channel == 'facebook') {
        params = {"type": 'fb_inbox', "offset": 0, 'limit': 10, 'id_key': id};
      } else if (typeChat == 'inbox' && channel == 'zalo') {
        params = {"type": 'zalo_inbox', "offset": 0, 'limit': 10, 'id_key': id};
        // url = '${ConstantBase.getMessageDetail}$id';
      }
      //{{url}}api/v3/chat/chatdetail-key/3905531048227821508_2724886159161384491?limit=15&order_by=id:desc&page=1

      var response =
          await apiDioHttpProvider.dioGetRequest(url, params: params);
      print('fetchingMessage params $response');
      return response;
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  Future fetchMessageLoadMore(
      String? id, int dataOffset, String? typeChat, String? channel) async {
    try {
      Map<String, dynamic>? params = {"limit": 10, "offset": dataOffset};

      String url = 'v2/chat/getContentDetail';

      if (typeChat == 'liveChat' || channel == 'chat') {
        params['type'] = 'live_chat';
        params['visitor_jid'] = id;
      } else if (typeChat == 'comment' || channel == 'facebook') {
        //fb_comment ko có vì sẽ trả full
        params['type'] = 'fb_inbox';
        params['id_key'] = id;
      } else if (channel == 'zalo' && typeChat == 'inbox') {
        params['type'] = 'zalo_inbox';
        params['id_key'] = id;
      }
      //{{url}}api/v3/chat/chatdetail-key/3905531048227821508_2724886159161384491?limit=15&order_by=id:desc&page=1
      print(params);
      var response =
          await apiDioHttpProvider.dioGetRequest(url, params: params);
      //ConstantBase.getContentComment
      return response;
    } on AppException catch (e) {
      return Future.error(e);
    }
    // on TimeoutException {
    //   return Future.error(AppString.textInternetFail);
    // } on BadRequestException {
    //   return Future.error('Page not found');
    // } on PageNotFoundException {
    //   return Future.error(AppString.textSearchFailNameContact);
    // } on SyntaxRequestException {
    //   return Future.error('Check character!');
    // } on UnauthorisedException catch (e) {
    //   return Future.error(e.toString());
    // }
  }

  Future<QuickChat>? fetchQuickChat(int? page, int? limit) async {
    var url = 'v3/quickchat?';
    Map<String, dynamic>? params = {
      "page": '1',
      "limit": '20',
      "order_by": "datecreate:desc,id:asc",
    };

    try {
      var response =
          await apiDioHttpProvider.dioGetRequest(url, params: params);
      return QuickChat.fromRawJson(response['data']);
    } catch (e) {
      return Future.error(e);
    }
  }

  Future fetchChatUnRead() async {
    try {
      final response = await apiDioHttpProvider
          .dioGetRequest('v3/chat', params: {
        "offset": 0,
        "limit": 10,
        "option": 'no_closed',
        "type": 'inbox'
      }); //{{url}}api/v3/chat?page=1&limit=10&order_by=datecreate:desc,id:asc&GetAll=1&isSeen=1
      print('=>>>>> fetchChatUnRead res $response');
      return response;
    } on AppException catch (e) {
      return Future.error(e);
    }
    // on TimeOutException {
    //   return Future.error(AppString.textInternetFail);
    // } on PageNotFoundException {
    //   return Future.error('Page not found');
    // } on ManyRequestException {
    //   return Future.error('Many requester to Server');
    // } on BadRequestException {
    //   return Future.error("Bad Request");
    // } on NoPermissionException {
    //   return Future.error("You don't have access");
    // }
  }

  Future getChatsPinedRepo(String id) async {
    try {
      //{{url}}api/v3/chat/pin-list/2240984329355646190_2724886159161384491
      final response =
          await apiDioHttpProvider.dioGetRequest('v3/chat/pin-list/$id');
      print('getChatsPinedRepo $response');
      return response;
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  Future<bool> insertPinMess(String id) async {
    try {
      //{{url}}api/v3/chat/pin-message/17499  ----> api ghim chat
      final response =
          await apiDioHttpProvider.dioPostRequest('v3/chat/pin-message/$id');
      print(
          'insertPinMess ${response['message'].toString().contains('Message already pinned')}');
      if (response['message'].toString().contains('Message already pinned')) {
        print('Exist pin');
        return false;
      } else {
        print('Success pin');
        return true;
      }
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  Future<bool> removePined(String id) async {
    try {
      //{{url}}api/v3/chat/pin-remove/457
      final response =
          await apiDioHttpProvider.dioDeleteRequest('v3/chat/pin-remove/$id');
      print("remove Pined $response");
      if (response['message'] == "Successfully") {
        return true;
      } else {
        return false;
      }
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

// get list agent online
  getUsersOnline() async {
    try {
      return await apiDioHttpProvider.dioGetRequest('v3/chat/getAllUserOnline');
    } catch (e, st) {
      log('error users online $e , stacktrace $st');
    }
  }

//forward chat for agent online
  onForWardChat(
      {String idChat = '', String idUser = '', String channel = ''}) async {
    try {
      final formData =
          FormData.fromMap({"channel": channel, "user_id": idUser});
      return await apiDioHttpProvider.dioPostRequest('v3/chat/forward/$idChat',
          body: formData);
    } catch (e, st) {
      log('error users online $e , stacktrace $st');
    }
  }

  bool _isImage(String path) {
    final mimeType = lookupMimeType(path);

    return mimeType!.startsWith('image/');
  }

//send file to server
  onSendImage(
      {String? idPage,
      String? keyId,
      String? channel,
      required File files}) async {
    try {
      String fileName = files.path.split('/').last;
      bool isImage = _isImage(fileName);
      MultipartFile resultFile =
          await MultipartFile.fromFile(files.path, filename: fileName);
      FormData formData = FormData.fromMap({
        'id_page': idPage,
        'key_id': keyId,
        "channel": channel,
        if (isImage) "image": resultFile,
        if (!isImage) 'file': resultFile
      });

      var result = await apiDioHttpProvider
          .dioPostRequest('v2/chat/sendMessage', body: formData);
      log('send file success $result');
    } catch (e, st) {
      log('catch send file $e , st $st');
    }
  }

  Future handleLikeComment(String idChat, int isLike) async {
    final params = {
      "comment_id": idChat,
      "is_like": isLike,
      "channel": "facebook",
    };
    return await apiDioHttpProvider.dioPutRequest('v2/chat/likeComment',
        params: params);
  }

  handleReplyComment(
      String? idPage, String? keyComment, String? keySend, String? content,
      {File? file}) async {
    try {
      late MultipartFile fileData;
      if (file != null) {
        fileData = await MultipartFile.fromFile(file.path,
            filename: file.path.split('/').last);
      }
      FormData params = FormData.fromMap({
        "id_page": idPage,
        "key_comment": keyComment,
        "key_send_comment": keySend,
        "channel": "facebook",
        if (content != '') "message": content,
        if (file != null) "image": fileData
      });

      return await apiDioHttpProvider.dioPostRequest('v2/chat/sendComment',
          body: params);
    } on AppException catch (e, st) {
      log('handle reply bug  $e ==== > st $st');
      return Future.error(e);
    }
  }

  removeItemChat(String id) async {
    //api/v2/chat/deleteComment
    final params = {"channel": "facebook", "comment_id": id};
    return await apiDioHttpProvider.dioDeleteRequest('v2/chat/deleteComment',
        params: params);
  }

  sendFileLiveChat(File file, String visitorJid) async {
    try {
      String url = "https://socket-uat-mobile-app.midesk.vn/live-chat/send";
      final user = UserLocator().getUser();
      final id = user.data_user.agent_id;
      final groupId = user.data_user.groupId;
      final name = user.data_user.fullname;
      late MultipartFile fileData;
      if (file != null) {
        fileData = await MultipartFile.fromFile(file.path,
            filename: file.path.split('/').last);
      }
      FormData params = FormData.fromMap({
        "file": fileData,
        "visitor_jid": visitorJid,
        "groupid": "$groupId",
        "from": "$id",
        "name": name
      });
      var data = await apiDioHttpProvider.dioPostRequest(url, body: params);

      return data;
    } on AppException catch (e, stacktrace) {
      log('dadada $e ,, stt $stacktrace ');
      return Future.error(e);
    }
  }
}
