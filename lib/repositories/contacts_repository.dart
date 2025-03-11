// ignore_for_file: unused_catch_clause

import 'dart:async';
import 'dart:developer';
import 'package:flutter/foundation.dart';
import 'package:midesk/model/chat/MessageDetail.dart';
import 'package:midesk/model/home/contacts/ZaloID.dart';
import 'package:midesk/model/order/ProfileCustomer.dart';
import 'package:midesk/network/api_provider/contacts_api.dart';
import 'package:midesk/network/app_exception.dart';
import 'package:midesk/network/rest_api.dart';
import '../model/home/contacts/contact.dart';
import '../model/home/contacts/contacts.dart';
import '../model/home/ticket/ticket/tags.dart';
import '../screen/home_screen/bottomNav/customer/screen_profile.dart';
import '../service/service_singleton.dart';
import '../utils/app_string.dart';

class ContactsRepo {
  ContactAPI api = ContactAPI();
// list contacts
  Future fetchContacts({int page = 1, String search = ''}) async {
    try {
      var rs = await api.getRawFetchcontacts(page: page, search: search);
      return rs;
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
    // }
  }

  //create contact
  Future createContactRepo({required DataContacts contact}) async {
    try {
      var data = await api.createContactAPI(contact: contact);
      return data;
    } on AppException catch (error) {
      return Future.error(error);
    }
  }
  // Future createContactRepo({required DataContacts contact}) async {
  //   try {
  //     var data = await api.createContactAPI(contact: contact);
  //     return data;
  //   } on TimeOutException {
  //     throw TimeOutException(message: 'failedd');
  //   } on BadRequestException {
  //     return Future.error('Data already exists!');
  //   } on ManyRequestException {
  //     return Future.error('Many requester to server');
  //   } on PageNotFoundException {
  //     return Future.error("Page not found");
  //   } on SyntaxRequestException {
  //     return Future.error('Phone number can\'t contain characters! ');
  //   }
  // }

  Future searchContactsRepo(String data) async {
    try {
      var rs = await api.searchContactAPI(data);
      if (rs != null) {
        return rs;
      } else {
        return [];
      }
    }
    //  on AppException catch(e){
    //   return Future.error((e);)
    // }
    on TimeoutException catch (e) {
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
  Future<Contact> fetchDetailContact(int id, {TypeContact type = TypeContact.fromMain}) async {
    try {
      var rs = await api.fetchDetailContact(id, type: type);
      if (type == TypeContact.fromChat || type == TypeContact.fromMain) {
        return Contact.fromJson(rs['data']);
      } else {
        return compute(convertChatContact, rs);
      }
    } on AppException catch (e) {
      return Future.error(e);
    }
    // on TimeoutException catch (e) {
    //   return Future.error('Cannot communication to Server');
    // } on BadRequestException catch (e) {
    //   return Future.error('Page not found');
    // } on PageNotFoundException catch (e) {
    //   return Future.error('Page not found');
    // } on SyntaxRequestException catch (e) {
    //   return Future.error('Check character!');
    // } on UnauthorisedException catch (e) {
    //   return Future.error(e.toString());
    // }
  }

  static Contact convertChatContact(Map<String, dynamic> rs) {
    return ProfileCustomer.convertChatContact(ProfileCustomer.fromJson(rs['data']));
  }

  Future<List<Relation>> getRelationships() async {
    try {
      var data = await api.getRelationships();
      // var ks = data['data']['data'].map((e) {
      //   Relationship.fromRawJson(e);
      // }).toList();
      List<Relation> rs = (data['data']['data'] as List).map((e) => Relation.fromRawJson(e)).toList();
      return rs;
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  Future<List<Tags>> getTags() async {
    try {
      var data = await api.getTags();
      // var ks = data['data']['data'].map((e) {
      //   Relationship.fromRawJson(e);
      // }).toList();
      List<Tags> rs = (data['data']['data'] as List).map((e) => Tags.fromJson(e)).toList();
      return rs;
    } on AppException catch (e) {
      print(e.toString());
      return Future.error(e);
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
    } on AppException catch (e) {
      print(e.toString());
      return Future.error(e);
    }
  }

  Future<List<Group>> getGroup() async {
    try {
      var data = await api.getGroup();
      // var ks = data['data']['data'].map((e) {
      //   Relationship.fromRawJson(e);
      // }).toList();
      List<Group> rs = (data['data']['data'] as List).map((e) => Group.fromRawJson(e)).toList();
      return rs;
    } on AppException catch (e) {
      print(e.toString());
      return Future.error(e);
    }
  }

  updateContact() async {
    await api.updateContact();
  }

  Future updatePhoneEmail(String? phone, String? email, int id, int? indexEmail, int? indexPhone, int? idTag, int? idAssign, String? name) async {
    print('id of Tag $idTag');
    try {
      return await api.updatePhoneEmail(phone, email, id, indexEmail, indexPhone, idTag, idAssign, name);
    } on TimeOutException {
      return Future.error(AppString.textInternetFail);
    } on BadRequestException {
      return Future.error('Data already exists!');
    } on PageNotFoundException {
      return Future.error('Data already exists!');
    } on ManyRequestException {
      return Future.error('Many requester to server');
    } on ExistsException {
      return Future.error('duplicate');
    } on SyntaxRequestException {
      return Future.error('Character length error! Characters must be more than 6');
    }
  }

  Future createNewPhone(String phone, int id) async {
    try {
      return await api.updateNewPhone(phone, id);
    } on TimeOutException {
      return Future.error(AppString.textInternetFail);
    } on BadRequestException {
      return Future.error('Data already exists!');
    } on ManyRequestException {
      return Future.error('Many requester to server');
    } on ExistsException {
      return Future.error('Data already exists!');
    } on SyntaxRequestException {
      return Future.error('Character length error! Characters must be more than 6');
    } on PageNotFoundException {
      return Future.error('Please check again');
    }
  }

  Future sendSMS(BranchSMS branch, TypeSend typeSend, String name, String number, String content, String idContact) async {
    try {
      await api.sendSMS(branch, typeSend, name, number, content, idContact);
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  Future<MainSMS> getBranchSMS() async {
    try {
      var data = await api.getBranchSMS();
      var main = MainSMS.fromJson(data['data']);
      return main;
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  Future<List<FieldsOA>> getOaZNS() async {
    try {
      var data = await api.getOaZNS();
      var main = (data['data'] as List).map((e) => FieldsOA.fromJson(e)).toList();
      return main;
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  Future createNewEmail(String email, int id) async {
    try {
      return await api.updateNewEmail(email, id);
    } on TimeOutException {
      return Future.error(AppString.textInternetFail);
    } on ExistsException {
      return Future.error('duplicate');
    } on BadRequestException {
      return Future.error('Data already exists!');
    } on ManyRequestException {
      return Future.error('Many requester to server');
    } on SyntaxRequestException {
      return Future.error('Character length error! Characters must be more than 6');
    } on PageNotFoundException {
      return Future.error('Please check again');
    }
  }

  Future deletePhone(int index, int id) async {
    try {
      return api.deletePhone(index, id);
    } on TimeOutException {
      return Future.error(AppString.textInternetFail);
    } on BadRequestException catch (e) {
      return Future.error('Data already exists!');
    } on ManyRequestException {
      return Future.error('Many requester to server');
    } on PageNotFoundException {
      return Future.error("Failed");
    } on SyntaxRequestException {
      return Future.error('Character length error! Characters must be more than 6');
    }
  }

  Future deleteEmail(int index, int id) async {
    try {
      return api.deleteEmail(index, id);
    } on TimeOutException {
      return Future.error(AppString.textInternetFail);
    } on BadRequestException catch (e) {
      return Future.error('Data already exists!');
    } on ManyRequestException {
      return Future.error('Many requester to server');
    } on PageNotFoundException {
      return Future.error(AppString.textSearchFailNameContact);
    } on SyntaxRequestException {
      return Future.error('Character length error! Characters must be more than 6');
    }
  }

  Future createCompany({required textName, required String textPhone, String? textEmail, String? textAddress, required int id}) async {
    try {
      var data = await api.createCompany(textName: textName, text2: textPhone, textEmail: textEmail ?? "", textAddress: textAddress ?? "", id: id);
      return data;
    } on TimeOutException {
      return Future.error(AppString.textInternetFail);
    } on BadRequestException catch (e) {
      return Future.error('Data already exists!');
    } on ManyRequestException {
      return Future.error('Many requester to server');
    } on PageNotFoundException {
      return Future.error('Please check again!');
    } on SyntaxRequestException {
      return Future.error('Character length error! Characters must be more than 6');
    }
  }

  Future deleteCompany(int idContact, idCompany) async {
    await api.deleteCompany(idContact, idCompany);
  }

  Future updatePositionAdress(String email, position, facebook, zalo, int id) async {
    try {
      var data = await api.updatePositionAdress(email, position, facebook, zalo, id);
      print("update fb $data ");
    } on AppException catch (e) {
      return Future.error(e);
    }
    // on TimeOutException {
    //   return Future.error(AppString.textInternetFail);
    // } on BadRequestException catch (e) {
    //   return Future.error('Data already exists!');
    // } on ManyRequestException {
    //   return Future.error('Many requester to server');
    // } on PageNotFoundException {
    //   return Future.error(AppString.textSearchFailNameContact);
    // } on SyntaxRequestException {
    //   return Future.error('Character length error! Characters must be more than 6');
    // }
  }

  Future removeAddPosGroupRelaRepo(int id, int? deleteAdd, int? deletePos, int? deleteGroup, int? deleteRela, int? facebook, int? zalo) async {
    try {
      await api.removeAddPosGroupRela(id, deleteAdd, deletePos, deleteGroup, deleteRela, facebook, zalo);
    } on TimeOutException {
      return Future.error(AppString.textInternetFail);
    } on BadRequestException catch (e) {
      return Future.error('Data already exists!');
    } on ManyRequestException {
      return Future.error('Many requester to server');
    } on PageNotFoundException {
      return Future.error(AppString.textSearchFailNameContact);
    } on SyntaxRequestException {
      return Future.error('Character length error! Characters must be more than 6');
    }
  }

  Future addRelationship(int? idRela, int idContact, int? idGroup) async {
    try {
      await api.addRelationship(idRela, idContact, idGroup);
    } on TimeOutException {
      return Future.error(AppString.textInternetFail);
    } on BadRequestException catch (e) {
      return Future.error('Data already exists!');
    } on ManyRequestException {
      return Future.error('Many requester to server');
    } on PageNotFoundException {
      return Future.error(AppString.textSearchFailNameContact);
    } on SyntaxRequestException {
      return Future.error('Character length error! Characters must be more than 6');
    }
  }

  Future removeTag(int id, int? idTag, int? idAgent) async {
    try {
      await api.removeTag(id, idTag, idAgent);
    } on TimeOutException {
      return Future.error(AppString.textInternetFail);
    } on BadRequestException catch (e) {
      return Future.error('Data already exists!');
    } on ManyRequestException {
      return Future.error('Many requester to server');
    } on PageNotFoundException {
      return Future.error(AppString.textSearchFailNameContact);
    } on SyntaxRequestException {
      return Future.error('Character length error! Characters must be more than 6');
    }
  }

  Future deleteContactRepo(int id) async {
    try {
      await api.deleteContact(id);
    } on TimeOutException {
      return Future.error(AppString.textInternetFail);
    } on BadRequestException {
      return Future.error('Data already exists!');
    } on ManyRequestException {
      return Future.error('Many requester to server');
    } on PageNotFoundException {
      return Future.error(AppString.textSearchFailNameContact);
    } on SyntaxRequestException {
      return Future.error('Character length error! Characters must be more than 6');
    }
  }

  sendZNS(
      {required String idContact,
      required String name,
      required String phone,
      required List<String> fields,
      required String oaId,
      required String templateId}) async {
    try {
      await api.sendZNS(fields: fields, idContact: idContact, name: name, oaId: oaId, phone: phone, templateId: templateId);
    } on TimeOutException {
      return Future.error("Failed");
    }
  }

  Future getActivityRepo(int id) async {
    try {
      return await api.getActivityAPI(id);
    } on AppException catch (e) {
      return Future.error(e);
    }
    // on TimeOutException {
    //   return Future.error(AppString.textInternetFail);
    // } on BadRequestException {
    //   return Future.error('Data already exists!');
    // } on ManyRequestException {
    //   return Future.error('Many requester to server');
    // } on PageNotFoundException {
    //   return Future.error(AppString.textSearchFailNameContact);
    // } on SyntaxRequestException {
    //   return Future.error('Character length error! Characters must be more than 6');
    // }
  }

  Future<List<ZaloId>> getListZaloID() async {
    try {
      var data = await api.getListZaloAPI();
      var result = (data['data'] as List).map((e) => ZaloId.fromJson(e)).toList();
      return result;
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  Future handleMergeContact({String mainID = '', List<String> subID = const []}) async {
    try {
      return await api.handleMergeContact(mainID: mainID, subID: subID);
    } on AppException catch (e) {
      return Future.error(e);
    }
  }
}
