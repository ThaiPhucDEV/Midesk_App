import 'dart:async';

import 'package:dio/dio.dart';
import 'package:midesk/model/chat/MessageDetail.dart';
import 'package:midesk/network/api_provider/contacts_api.dart';
import 'package:midesk/network/app_exception.dart';
import 'package:midesk/network/rest_api.dart';
import 'package:midesk/network/timeoutException.dart';

import '../model/home/contacts/contact.dart';
import '../model/home/contacts/contacts.dart';
import '../model/home/ticket/ticket/tags.dart';
import '../utils/app_string.dart';

class ContactsRepo {
  ContactAPI api = ContactAPI();
  DioHttpProvider _apiDioHttpProvider = DioHttpProvider();

// list contacts
  Future fetchContacts({int page = 1}) async {
    try {
      var rs = await api.getRawFetchcontacts(page: page);
      return rs;
    } on TimeOutException catch (e) {
      return Future.error(AppString.textInternetFail);
    } on PageNotFoundException catch (e) {
      return Future.error('Page not found');
    } on ManyRequestException catch (e) {
      return Future.error('Many requester to Server');
    } on BadRequestException catch (e) {
      return Future.error("Bad Request");
    }
  }

  //create contact
  Future createContactRepo({required DataContacts contact}) async {
    try {
      var data = await api.createContactAPI(contact: contact);
      return data;
    } on TimeOutException catch (e) {
      return Future.error(AppString.textInternetFail);
    } on BadRequestException catch (e) {
      return Future.error('Data already exists!');
    } on ManyRequestException catch (e) {
      return Future.error('Many requester to server');
    } on PageNotFoundException catch (e) {
      return Future.error("Page not found");
    } on SyntaxRequestException catch (e) {
      return Future.error(
          'Character length error! Characters must be more than 2');
    }
  }

  Future searchContactsRepo(String data) async {
    try {
      var rs = await api.searchContactAPI(data);
      if (rs != null) {
        return rs;
      } else {
        return [];
      }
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

  //detail contact fetchDetailContact
  Future<Contact> fetchDetailContact(int id) async {
    try {
      var rs = await api.fetchDetailContact(id);
      var data = Contact.fromJson(rs['data']); //.data!;
      print('detail Contact from api');
      print(data.toString());
      return data;
    } on TimeoutException catch (e) {
      return Future.error('Cannot communication to Server');
    } on BadRequestException catch (e) {
      return Future.error('Page not found');
    } on PageNotFoundException catch (e) {
      return Future.error('Page not found');
    } on SyntaxRequestException catch (e) {
      return Future.error('Check character!');
    } on UnauthorisedException catch (e) {
      return Future.error(e.toString());
    }
  }

  Future<List<Relationship>> getRelationships() async {
    try {
      var data = await api.getRelationships();
      // var ks = data['data']['data'].map((e) {
      //   Relationship.fromRawJson(e);
      // }).toList();
      List<Relationship> rs = (data['data']['data'] as List)
          .map((e) => Relationship.fromRawJson(e))
          .toList();
      return rs;
    } catch (e) {
      print(e.toString());
      throw UnimplementedError();
    }
  }

  Future<List<Tags>> getTags() async {
    try {
      var data = await api.getTags();
      // var ks = data['data']['data'].map((e) {
      //   Relationship.fromRawJson(e);
      // }).toList();
      List<Tags> rs =
          (data['data']['data'] as List).map((e) => Tags.fromJson(e)).toList();
      return rs;
    } catch (e) {
      print(e.toString());
      throw UnimplementedError();
    }
  }

  Future<List<dynamic>> getOwners() async {
    try {
      var data = await api.getOwners();
      // var ks = data['data']['data'].map((e) {
      //   Relationship.fromRawJson(e);
      // }).toList();
      List<dynamic> rs = (data['data']['data']);
      return rs;
    } catch (e) {
      print(e.toString());
      throw UnimplementedError();
    }
  }

  Future<List<Group>> getGroup() async {
    try {
      var data = await api.getGroup();
      // var ks = data['data']['data'].map((e) {
      //   Relationship.fromRawJson(e);
      // }).toList();
      List<Group> rs = (data['data']['data'] as List)
          .map((e) => Group.fromRawJson(e))
          .toList();
      return rs;
    } catch (e) {
      print(e.toString());
      throw UnimplementedError();
    }
  }

  updateContact() async {
    await api.updateContact();
  }

  Future updatePhoneEmail(
      String? phone, String? email, int id, int? indexEmail, int? indexPhone) {
    var rs = api.updatePhoneEmail(phone, email, id, indexEmail, indexPhone);
    return rs;
  }

  Future createNewPhone(
    String phone,
    int id,
  ) {
    var rs = api.updateNewPhone(phone, id);
    return rs;
  }

  Future createNewEmail(
    String email,
    int id,
  ) {
    var rs = api.updateNewEmail(email, id);
    return rs;
  }

  Future deletePhone(int index, int id) async {
    try {
      return api.deletePhone(index, id);
    } on Exception catch (e) {
      return e;
    }
  }

  Future deleteEmail(int index, int id) async {
    try {
      return api.deleteEmail(index, id);
    } on Exception catch (e) {
      return e;
    }
  }

  Future createCompany(
      {required text,
      required String text2,
      String? text3,
      String? text4,
      required int id}) async {
    try {
      return api.createCompany(
          text: text,
          text2: text2,
          text3: text3 ?? "",
          text4: text4 ?? "",
          id: id);
    } catch (e) {
      throw UnimplementedError();
    }
  }

  Future deleteCompany(int idContact, idCompany) async {
    await api.deleteCompany(idContact, idCompany);
  }

  Future updatePositionAdress(String email, position, int id) async {
    await api.updatePositionAdress(email, position, id);
  }

  Future deleteAddress(int id) async {
    await api.deleteAddress(id);
  }
}
