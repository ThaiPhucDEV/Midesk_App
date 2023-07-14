import 'package:midesk/model/chat/MessageDetail.dart';
import 'package:midesk/model/home/contacts/contacts.dart';
import 'package:midesk/network/app_exception.dart';
import 'package:midesk/network/constants_base.dart';

import '../rest_api.dart';

class ContactAPI {
  final _apiDioHttpProvider = DioHttpProvider();
  Future<Map<dynamic, dynamic>> getRawFetchcontacts({int page = 1}) async {
    try {
      var params = {
        'order_by': 'id:asc,contact_id:desc',
        'page': page,
        'limit': 15
      };
      // var res = await _apiDioHttpProvider.dioGetRequestWithV2('contact',
      //     params: params);
      var res = await _apiDioHttpProvider
          .dioGetRequest(ConstantBase.getContacts, params: params);

      return res;
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  // create contact
  Future createContactAPI({required DataContacts contact}) async {
    String url = 'contact';
    Map<String, dynamic> body = {
      'fullname': contact.fullname,
      'phone': contact.phone,
      'email': contact.email,
      'address': contact.address
    };
    try {
      // await _apiDioHttpProvider.dioPostRequest(url, body: body);
      await _apiDioHttpProvider.dioPostRequest(ConstantBase.getAllContact,
          body: body);
    } on AppException catch (e) {
      print(e.toString());
      return Future.error(e);
    }
  }

  Future searchContactAPI(String value) async {
    try {
      String url = 'contact';
      var params = {
        "search_all": "$value",
        "order_by": "id:asc,contact_id:desc"
      };
      // var res =
      //     await _apiDioHttpProvider.dioGetRequestWithV2(url, params: params);
      var res = await _apiDioHttpProvider
          .dioGetRequest(ConstantBase.getContactsV2, params: params);

      //print('data search contact ' + res.toString());
      return res;
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

//fetch details contact
  Future<Map<String, dynamic>> fetchDetailContact(int id) async {
    try {
      // var res = await _apiDioHttpProvider.dioGetRequestWithV2(Url);
      var res = await _apiDioHttpProvider
          .dioGetRequest('${ConstantBase.getContactsV2}$id');
      return res;
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  Future getRelationships() async {
    try {
      var body = {'page': 1, 'order_by': "groupid:desc,id:asc"};
      var rs =
          await _apiDioHttpProvider.dioGetRequest('v3/Relation', params: body);
      //print('this is data from Relationship ' + rs.toString());
      return rs;
    } catch (e) {
      print(e.toString());
      throw UnimplementedError();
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
      //print('this is data from Tag ' + rs.toString());
      return rs;
    } catch (e) {
      print(e.toString());
      throw UnimplementedError();
    }
  }

  Future getOwners() async {
    try {
      // var body = {'page': 1, 'order_by': "groupid:desc,id:asc"};
      var rs = await _apiDioHttpProvider.dioGetRequest('v3/agent');
      //print('this is data from getOwners ' + rs.toString());
      return rs;
    } catch (e) {
      print(e.toString());
      throw UnimplementedError();
    }
  }

  Future getGroup() async {
    try {
      var body = {'search': "type<like>contact"};
      var rs = await _apiDioHttpProvider.dioGetRequest('v3/group/customer',
          params: body);
      //print('this is data from getOwners ' + rs.toString());
      return rs;
    } catch (e) {
      print(e.toString());
      throw UnimplementedError();
    }
  }

  updateContact() async {
    try {
      var body = {'search': "type<like>contact"};
      var rs = await _apiDioHttpProvider.dioGetRequest('v3/group/customer',
          params: body);
      //print('this is data from getOwners ' + rs.toString());
      return rs;
    } catch (e) {
      print(e.toString());
      throw UnimplementedError();
    }
  }
}
