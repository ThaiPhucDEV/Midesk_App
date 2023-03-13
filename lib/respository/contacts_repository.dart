import 'package:dio/dio.dart';
import 'package:midesk/libs/api_provider/contacts_api.dart';
import 'package:midesk/network/app_exception.dart';
import 'package:midesk/network/rest_api.dart';
import 'package:midesk/network/timeoutException.dart';

import '../model/home/contacts/contact.dart';
import '../model/home/contacts/contacts.dart';
import '../utils/app_string.dart';

class ContactsRepo {
  ContactAPI api = ContactAPI();
  DioHttpProvider _apiDioHttpProvider = DioHttpProvider();

// list contacts
  Future<Contacts> fetchContacts() async {
    try {
      var rs = await api.getRawFetchcontacts();
      var data = Contacts.fromJson(rs['data']); //.data!;
      if (data == null) {
        throw TimeOutException();
      }
      print('data get from api Contacts');
      print(data.toString());
      return Contacts(data: data.data);
    } on TimeOutException catch (e) {
      return Future.error(AppString.textInternetFail);
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  //create contact
  Future createContactRepo({required DataContacts contact}) async {
    try {
      var data = await api.createContactAPI(contact: contact);
      return data;
    } on BadRequestException catch (e) {
      return Future.error(e);
    }
    // .onError((error, stackTrace) {
    //     print(error.toString());
    //     print(stackTrace.toString());
    //     return Future.error(error.toString());
    //   });
  }

  Future searchContactsRepo(String data) async {
    try {
      var rs = await api.searchContactAPI(data);
      var res = Contacts.fromJson(rs['data']);
      return res;
    } on AppException catch (e) {
      return Future.error(e.toString());
    }
  }

  //detail contact fetchDetailContact
  Future<Contact> fetchDetailContact(int id) async {
    try {
      var rs = await api.fetchDetailContact(id);
      var data = Contact.fromJson(rs['data']); //.data!;
      print('detail Contact from api');
      print(data.toString());
      return data;
    } on Exception catch (e) {
      return Future.error(e);
    }
  }
  //tickets contact

  //activity contact
}
