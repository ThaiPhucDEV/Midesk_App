import 'dart:async';

import 'package:dio/dio.dart';
import 'package:midesk/service/api_provider/contacts_api.dart';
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
      var data = Contacts.fromJson(rs['data']);
      return Contacts(data: data.data);
    } on TimeOutException catch (e) {
      return Future.error(e.message);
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
      return Future.error('Cannot communication to Server');
    } on BadRequestException catch (e) {
      return Future.error('Data already exists!');
    } on ManyRequestException catch (e) {
      return Future.error('Many requester to server');
    } on PageNotFoundException catch (e) {
      return Future.error("Page not found");
    } on SyntaxRequestException catch (e) {
      return Future.error(
          'Character length error! Characters must be more than 6');
    }
  }

  Future searchContactsRepo(String data) async {
    try {
      var rs = await api.searchContactAPI(data);
      var res = Contacts.fromJson(rs['data']);
      return res;
    } on TimeoutException catch (e) {
      return Future.error('Cannot communication to Server');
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
  //tickets contact

  //activity contact
}
