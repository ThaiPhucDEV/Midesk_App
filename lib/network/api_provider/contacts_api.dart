import 'dart:developer';

import 'package:midesk/model/chat/MessageDetail.dart';
import 'package:midesk/model/home/contacts/contacts.dart';
import 'package:midesk/network/app_exception.dart';
import 'package:midesk/network/constants_base.dart';

import '../../model/home/contacts/contact.dart';
import '../../screen/home_screen/bottomNav/customer/screen_profile.dart';
import '../../service/service_singleton.dart';
import '../rest_api.dart';

class ContactAPI {
  final _apiDioHttpProvider = locator<DioHttpProvider>();
  Future<Map<dynamic, dynamic>> getRawFetchcontacts(
      {int page = 1, String search = ''}) async {
    try {
      var body = {
        'order_by': 'id:asc,contact_id:desc',
        'page': page,
        'limit': 15,
        "search_all": search
      };
      // var res = await _apiDioHttpProvider.dioGetRequestWithV2('contact',
      //     params: params);
      var res = await _apiDioHttpProvider
          .dioGetRequest(ConstantBase.getContacts, params: body);
      return res;
    } on AppException catch (e) {
      print("fetch contact $e");
      return Future.error(e);
    }
  }

  // create contact
  Future createContactAPI({required DataContacts contact}) async {
    Map<String, dynamic> body = {
      'fullname': contact.fullname,
      'phone': contact.phone,
      'email': contact.email,
      'address': contact.address
    };
    //case 1
    // await _apiDioHttpProvider.dioPostRequest(ConstantBase.getAllContact, body: body).onError((AppException error, stackTrace) {
    //   print('bugg ' + error.toString());
    //   return Future.error(error);
    // });

    //case 2
    try {
      return await _apiDioHttpProvider
          .dioPostRequest(ConstantBase.getAllContact, body: body);
    } on AppException catch (e) {
      // } on AppException catch(e){
      print('bug createContactAPI $e');
      return Future.error(e);
    }
  }

  Future searchContactAPI(String value) async {
    try {
      String url = 'contact';
      var params = {
        "search_all": "$value",
        'limit': 12,
        "order_by": "id:asc,contact_id:desc"
      };
      // var res =
      //     await _apiDioHttpProvider.dioGetRequestWithV2(url, params: params);
      var res = await _apiDioHttpProvider
          .dioGetRequest(ConstantBase.getContactsV2, params: params);

      print('data search contact ' + res.toString());
      return res;
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

//fetch details contact
  Future<Map<String, dynamic>> fetchDetailContact(int id,
      {TypeContact type = TypeContact.fromMain}) async {
    try {
      // var res = await _apiDioHttpProvider.dioGetRequestWithV2(Url);
      if (type == TypeContact.fromMain || type == TypeContact.fromChat) {
        return await _apiDioHttpProvider
            .dioGetRequest('${ConstantBase.getContactsV2}$id');
      } else {
        return await _apiDioHttpProvider.dioGetRequest('v3/customer/$id');
      }
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  Future getRelationships() async {
    try {
      ////Relation?page=1&limit=12&order_by=datecreate:desc,id:asc&search=type<=>contact
      var body = {'page': 1, 'order_by': "groupid:desc,id:asc"};
      var rs =
          await _apiDioHttpProvider.dioGetRequest('v3/Relation', params: body);
      print('this is data from Relationship $rs');
      return rs;
    } on AppException catch (e) {
      print(e.toString());
      return Future.error(e);
    }
  }

  Future getTags() async {
    try {
      var body = {
        'page': 1,
        'order_by': "groupid:desc,id:asc",
        "search": "type<like>contact"
      };
      var rs = await _apiDioHttpProvider.dioGetRequest('v3/tag', params: body);
      print('this is data from Tag ' + rs.toString());
      return rs;
    } on AppException catch (e) {
      print(e.toString());
      return Future.error(e);
    }
  }

  Future getOwners() async {
    try {
      //    var body = {'page': 1, 'order_by': "groupid:desc,id:asc"};
      var rs = await _apiDioHttpProvider.dioGetRequest('v3/agent', params: {
        "limit": 100,
      });
      print('this is data from getOwners ' + rs.toString());
      return rs;
    } on AppException catch (e) {
      print(e.toString());
      return Future.error(e);
    }
  }

  Future getGroup() async {
    try {
      var body = {'search': "type<like>contact"};
      var rs = await _apiDioHttpProvider.dioGetRequest('v3/group/customer',
          params: body);
      print('this is data from getGroup ' + rs.toString());
      return rs;
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  updateContact() async {
    try {
      var body = {'search': "type<like>contact"};
      var rs = await _apiDioHttpProvider.dioGetRequest('v3/group/customer',
          params: body);
      print('this is data from getOwners ' + rs.toString());
      return rs;
    } on AppException catch (e) {
      print(e.toString());
      return Future.error(e);
    }
  }

  Future updatePhoneEmail(
    String? phone,
    String? email,
    int id,
    int? indexEmail,
    int? indexPhone,
    int? idTag,
    int? idAssign,
    String? name,
  ) async {
    try {
      Map<String, dynamic> body = {
        "email": {"index": indexEmail, "value": email},
        "phone": {"index": indexPhone, "value": phone},
        "tag": {"new": idTag},
        "assign_agent": {"new": idAssign}
      };
      Map<String, dynamic> body2 = {"fullname": "$name"};
      String url1 = "v2/contact/special-update";
      String url2 = name != null ? "v2/contact" : url1;
      var rs = await _apiDioHttpProvider.dioPutRequest('$url2/$id',
          params: name != null ? body2 : body);
      print('this is data from updatePhoneEmail ' + rs.toString());
      return rs;
    } on AppException catch (e) {
      print("this is BUG " + e.toString());
      return Future.error(e);
    }
  }

  updateNewPhone(String phone, int id) async {
    try {
      Map<String, dynamic> body = {
        "phone": {"value": phone}
      };
      var rs = await _apiDioHttpProvider
          .dioPutRequest('v2/contact/special-update/$id', params: body);
      print('this is data from updateNewPhone ' + rs.toString());
      return rs;
    } on AppException catch (e) {
      print(e.toString());
      return Future.error(e);
    }
  }

  Future getBranchSMS() async {
    try {
      var rs = await _apiDioHttpProvider //{{url}}api/v2/marketting/SMS-Template
          .dioGetRequest('v2/marketting/SMS-Template');
      log('getBranchSMS $rs');
      return rs;
    } on AppException catch (e) {
      log("getBranchSMS error $e");
      return Future.error(e);
    }
  }

  Future sendZNS(
      {required String idContact,
      required String name,
      required String phone,
      required List<String> fields,
      required String oaId,
      required String templateId}) async {
    //{{url}}api/v2/marketting/Send-SMS
    try {
      print("field $fields");
      Map<String, dynamic> params = {
        "id": idContact,
        "fullname": name,
        "phone": phone,
        "field": fields,
        "oa_id": oaId,
        "template_id": templateId
      };
      var rs = await _apiDioHttpProvider
          .dioPostRequest('v2/marketting/Send-ZNS', body: params);
      print('sendZNS $rs');
    } catch (e) {
      print(e.toString());
      return Future.error(e);
    }
  }

  Future sendSMS(BranchSMS branch, TypeSend typeSend, String number,
      String name, String content, String idContact) async {
    //{{url}}api/v2/marketting/Send-SMS
    try {
      Map<String, dynamic> params = {
        "brandname": branch.branchName,
        "type_send": typeSend.name,
        "id": idContact,
        "fullname": name,
        "recipient": number,
        "message": content
      };
      var rs = await _apiDioHttpProvider
          .dioPostRequest('v2/marketting/Send-SMS', params: params);
      print('sendSMS$rs');
    } catch (e) {
      print(e.toString());
      return Future.error(e);
    }
  }

  Future getOaZNS() async {
    try {
      var rs = await _apiDioHttpProvider //{{url}}api/v2/marketting/SMS-Template
          .dioGetRequest('v2/marketting/OA-List');
      print('getOaZNS' + rs.toString());
      return rs;
    } on AppException catch (e) {
      print(e.toString());
      return Future.error(e);
    }
  }

  updateNewEmail(String data, int id) async {
    try {
      Map<String, dynamic> body = {
        "email": {"value": data}
      };
      var rs = await _apiDioHttpProvider
          .dioPutRequest('v2/contact/special-update/$id', params: body);
      print('this is data from updateNewEmail $rs');
      return rs;
    } on AppException catch (e) {
      log("this is BUG updateNewEmail " + e.toString());
      return Future.error(e);
    }
  }

  Future deletePhone(int index, int id) async {
    try {
      var body = {
        "phone": {"index": index, "isDelete": 1}
      };
      var rs = await _apiDioHttpProvider
          .dioPutRequest('v2/contact/special-update/$id', params: body);
      return rs;
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  deleteEmail(int index, int id) async {
    var body = {
      "email": {"index": index, "isDelete": 1}
    };
    var rs = await _apiDioHttpProvider
        .dioPutRequest('v2/contact/special-update/$id', params: body);
    return rs;
  }

  Future createCompany(
      {required String textName,
      required String text2,
      String? textEmail,
      String? textAddress,
      required int id}) async {
    try {
      var body = {
        "company": {
          "fullname": textName,
          "phone": text2,
          "email": textEmail,
          "address": textAddress
        }
      };
      var rs = await _apiDioHttpProvider.dioPutRequest('v2/contact/$id',
          params: body);
      return rs;
    } catch (e) {
      print('status code , status mess');
      print(e.toString());
      return Future.error(e);
    }
  }

  Future deleteCompany(int idContact, idCompany) async {
    var body = {"contact_id": idContact};
    var rs = await _apiDioHttpProvider
        .dioDeleteRequest('v3/customer/relation/$idCompany', params: body);
    return rs;
  }

  updatePositionAdress(String address, position, facebook, zalo, int id) async {
    try {
      var body = {
        "address": address,
        "position": position,
        "facebook_name": facebook,
        "zalo_name": zalo
      };
      var rs = await _apiDioHttpProvider.dioPutRequest('v2/contact/$id',
          params: body);
      return rs;
    } catch (e) {
      print('update fbb $e');
      return Future.error(e);
    }
  }

  Future removeAddPosGroupRela(int id, int? deleteAdd, int? deletePos,
      int? deleteGroup, int? deleteRela, int? facebook, int? zalo) async {
    try {
      var body = {
        "position_delete": deletePos,
        "address_delete": deleteAdd,
        "group_delete": deleteGroup,
        "relation_delete": deleteRela,
        "facebook_delete": facebook,
        "zalo_delete": zalo,
      };
      var rs = await _apiDioHttpProvider.dioPutRequest('v2/contact/$id',
          params: body);
      return rs;
    } catch (e) {
      return Future.error(e);
    }
  }

  Future addRelationship(int? idRela, int idContact, int? idGroup) async {
    try {
      var body = {"relation_id": idRela, "group_id": idGroup};
      var rs = await _apiDioHttpProvider.dioPutRequest('v2/contact/$idContact',
          params: body);

      return rs;
    } catch (e) {
      return Future.error(e);
    }
  }

  removeTag(int id, int? idTag, int? idAgent) async {
    try {
      var body = {
        "tag": {"delete": idTag},
        "assign_agent": {"delete": idAgent}
      };
      var rs = await _apiDioHttpProvider
          .dioPutRequest('v2/contact/special-update/$id', params: body);

      return rs;
    } catch (e) {
      return Future.error(e);
    }
  }

  deleteContact(int id) async {
    try {
      var rs = await _apiDioHttpProvider.dioDeleteRequest('v3/contact/$id');
      return rs;
    } catch (e) {
      print("Delete RESPONSE $e");
      return Future.error(e);
    }
  }

  Future getActivityAPI(int id) async {
    var param = {"order_by": "id:desc"};
    try {
      var rs = await _apiDioHttpProvider
          .dioGetRequest('v2/contact/activities/$id', params: param);
      return rs;
    } catch (e) {
      print("getActivityAPI RESPONSE $e");
      return Future.error(e);
    }
  }

  Future getListZaloAPI() async {
    try {
      var rs =
          await _apiDioHttpProvider.dioGetRequest('v2/zalo/getZaloCallConfig');
      return rs;
    } catch (e) {
      print("getListZaloAPI RESPONSE $e");
      return Future.error(e);
    }
  }

  Future handleMergeContact(
      {String mainID = '', List<String> subID = const []}) async {
    try {
      subID.remove(mainID);
      String result = subID.join(",");
      var rs = await _apiDioHttpProvider.dioPostRequest(
          'v2/contact/megerContact',
          params: {'mainID': mainID, 'subID': result});
      print('Ket qua sau khi merge :$rs');
      return rs;
    } on AppException catch (e) {
      print("handleMergeContact RESPONSE $e");
      return Future.error(e);
    }
  }
}
