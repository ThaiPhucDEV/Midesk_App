import 'dart:math';

import 'package:bloc/bloc.dart';
import 'package:midesk/model/home/contacts/contacts.dart';
import 'package:midesk/respository/contacts_repository.dart';
import 'package:mifone_sdk_flutter/mifone_sdk_flutter.dart';
import '../../../model/chat/MessageDetail.dart';
import '../../../model/home/contacts/contact.dart';
import '../../../model/home/ticket/ticket/tags.dart';

part 'contact_state.dart';

class ContactsCubit extends Cubit<ContactsState> {
  ContactsCubit(this.contactsRepo) : super(ContactsState());
  late ContactsRepo contactsRepo;

  getRelationships() async {
    var data = await contactsRepo.getRelationships();
    emit(state.copyWith(relationships: data));
  }

  changeStateContact(Contact contact) {
    emit(state.copyWith(contact: state.contact.copyWith(phone: contact.phone)));
  }

  changeValueCompany(String company, String email) {
    emit(state.copyWith(
        contact:
            state.contact.copyWith(getCustomer: state.contact.getCustomer)));
  }

  getTags() async {
    var data = await contactsRepo.getTags();
    emit(state.copyWith(tags: data));
  }

  getGroup() async {
    var data = await contactsRepo.getGroup();
    emit(state.copyWith(group: data));
  }

  getOwners() async {
    var data = await contactsRepo.getOwners();
    emit(state.copyWith(owners: data));
  }

  //update contact
  assignNewData(Contact contact) {
    emit(state.copyWith(contact: contact));
  }

  //updateContact
  changeValueContact(
      {String? phone,
      String company = '',
      String? position,
      String? email,
      int? index}) {
    // if (company != '') {
    List<GetCustomer> data = state.contact.getCustomer.map((e) {
      if (state.contact.getCustomer.indexOf(e) == index) {
        //print('location $e');
        return e.copyWith(fullname: company);
      }
      return e;
    }).toList();
    emit(state.copyWith(contact: state.contact.copyWith(getCustomer: data)));
    // }

    //print('new data ==COMPANY ${state.contact.getCustomer}');
  }

  updateContact() async {
    await contactsRepo.updateContact();
  }

  // list contacts
  loadMoreContacts() async {
    emit(state.copyWith(canLoadmore: true));
    if (state.canLoadmore == false) {
      return;
    }
    emit(state.copyWith(page: state.page + 1));

    await contactsRepo.fetchContacts(page: state.page).then((value) {
      var newData = value['data']['data'] != null
          ? (value['data']['data'] as List)
              .map((e) => DataContacts.fromJson(e))
              .toList()
          : [];
      int lengthTotal = value['data']['total'];
      int lengthTo = value['data']['to'] ?? value['data']['total'];

      emit(
        state.copyWith(
            status: StateStatusContact.success,
            contacts: [...state.contacts, ...newData],
            canLoadmore: true,
            page: state.page),
      );
      if (lengthTo == lengthTotal) {
        emit(state.copyWith(canLoadmore: false));
      } else {
        emit(state.copyWith(canLoadmore: true));
      }
    }).onError((String error, stackTrace) {
      emit(state.copyWith(status: StateStatusContact.failure, message: error));
    });
  }

  isEdit(bool check) {
    emit(state.copyWith(isEdit: !check));
  }

  Future fetchContacts({int page = 1, bool refresh = false}) async {
    if (refresh == true) {
      emit(state.copyWith(status: StateStatusContact.loading, contacts: []));
    }
    await contactsRepo.fetchContacts(page: page).then((value) {
      int lengthTotal = value['data']['total'] ?? 0;
      int lengthTo = value['data']['to'] ?? 0;
      List<DataContacts> data = value['data']['data'] != null
          ? (value['data']['data'] as List)
              .map((e) => DataContacts.fromJson(e))
              .toList()
          : [];
          
      if (lengthTo == lengthTotal) {
        emit(state.copyWith(canLoadmore: false));
      } else {
        emit(state.copyWith(canLoadmore: true));
      }
      emit(state.copyWith(status: StateStatusContact.success, contacts: data));
    }).onError((String error, stackTrace) {
      emit(state.copyWith(status: StateStatusContact.failure, message: error));
    });
  }

  // //create contact
  // Future createContactCubit({required DataContacts contact}) async {
  //   await contactsRepo
  //       .createContactRepo(contact: contact)
  //       .then((value) =>
  //           emit(state.copyWith(status: StateStatusContact.submited)))
  //       .onError((String error, stackTrace) {
  //     emit(state.copyWith(status: StateStatusContact.failure, message: error));
  //   });
  // }

  Future fetchDetailContacts({int id = 315770}) async {
    emit(state.copyWith(status: StateStatusContact.loading));
    await contactsRepo.fetchDetailContact(id).then((value) {
      emit(state.copyWith(status: StateStatusContact.success, contact: value));
      initCompany();
    }).onError((String error, stackTrace) {
      emit(state.copyWith(status: StateStatusContact.failure, message: error));
    });
  }

  Future searchContactsCubit({required String data}) async {
    emit(state.copyWith(status: StateStatusContact.loadingSearch));
    await contactsRepo.searchContactsRepo(data).then((value) {
      var newValue = (value['data']['data'] as List)
          .map((e) => DataContacts.fromJson(e))
          .toList();

      int lengthTo = value['data']['to'];
      int lengthTotal = value['data']['total'];
      if (lengthTo == lengthTotal) {
        emit(state.copyWith(canLoadmore: false));
      } else {
        emit(state.copyWith(canLoadmore: true));
      }

      emit(state.copyWith(
          contacts: newValue, status: StateStatusContact.success));
    }).onError((String error, stackTrace) {
      emit(state.copyWith(status: StateStatusContact.failure, message: error));
    });
  }

  void initCompany() {
    emit(state.copyWith(initCompany: state.contact.getCustomer));
  }

  void GetInitCompany() {
    emit(state.copyWith(
        contact: state.contact.copyWith(getCustomer: state.initCompany)));
  }
}
