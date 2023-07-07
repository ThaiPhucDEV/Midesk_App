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
}
