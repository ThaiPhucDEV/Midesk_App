import 'dart:math';

import 'package:bloc/bloc.dart';
import 'package:midesk/model/home/contacts/contacts.dart';
import 'package:midesk/respository/contacts_repository.dart';
import '../../../model/chat/MessageDetail.dart';
import '../../../model/home/contacts/contact.dart';
import '../../../model/home/ticket/ticket/tags.dart';

part 'contact_state.dart';

class ContactsCubit extends Cubit<ContactsState> {
  ContactsCubit(this.contactsRepo) : super(ContactsState());
  late ContactsRepo contactsRepo;
//list relationship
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
    print('data from group $data');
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

  createNewPhone({required int id}) {
    try {
      contactsRepo.createNewPhone(state.phone, id).then((value) {
        contactsRepo.fetchDetailContact(id).then((data) {
          resetPhone();
          emit(state.copyWith(
              contact: state.contact.copyWith(phone: data.phone)));
        });
      });
    } catch (e) {
      throw UnimplementedError;
    }
  }

  createNewEmail({required int id}) {
    try {
      contactsRepo.createNewEmail(state.email, id).then((value) {
        contactsRepo.fetchDetailContact(id).then((data) {
          resetEmail();
          emit(state.copyWith(
              contact: state.contact.copyWith(email: data.email)));
        });
      });
    } catch (e) {
      throw UnimplementedError;
    }
  }

  deletePhone(int index) {
    contactsRepo.deletePhone(index, state.contact.id).then((value) {
      fetchDetailContacts(id: state.contact.id, refresh: false);
    });
  }

  deleteEmail(int index) {
    contactsRepo.deleteEmail(index, state.contact.id).then((value) {
      fetchDetailContacts(id: state.contact.id, refresh: false);
    });
  }

  resetPhone() {
    emit(state.copyWith(phone: ""));
  }

  resetEmail() {
    emit(state.copyWith(email: ""));
  }

  updatePositionAddress({String? address, String? position, int id = 0}) {
    try {
      contactsRepo
          .updatePositionAdress(address ?? state.contact.address,
              position ?? state.contact.position, state.contact.id)
          .then((value) {
        emit(state.copyWith(
            contact:
                state.contact.copyWith(address: address, position: position)));
        // fetchDetailContacts(id: state.contact.id, refresh: false);
      });
    } catch (e) {
      throw UnimplementedError;
    }
  }

  updatePhoneEmail(
      {String? phone,
      String? email,
      required int id,
      int? indexEmail,
      int? indexPhone}) {
    try {
      contactsRepo
          .updatePhoneEmail(
              state.phone, state.email, id, indexEmail, indexPhone)
          .then((value) {
        contactsRepo.fetchDetailContact(id).then((data) {
          resetPhone();
          resetEmail();
          emit(state.copyWith(contact: data));
        });
      });
    } catch (e) {
      throw UnimplementedError;
    }
  }

  changeNewPhone({required String phone}) {
    emit(state.copyWith(phone: phone, status: StateStatusContact.success));
    print('=new phone' + state.phone);
  }

  changeNewEmail({required String email}) {
    emit(state.copyWith(email: email, status: StateStatusContact.success));
    print('=new email ' + state.email);
  }

  //updateContact
  changeValueContact({
    String? phone,
    String? company,
    String? position,
    String? email,
    int? index,
  }) {
    // if (company != '') {
    String dbCompany = company ?? "";
    if (dbCompany != "") {
      List<GetCustomer> data = state.contact.getCustomer.map((e) {
        if (state.contact.getCustomer.indexOf(e) == index) {
          return e.copyWith(fullname: company);
        }
        return e;
      }).toList();
      emit(state.copyWith(contact: state.contact.copyWith(getCustomer: data)));
    }

    String dbPhone = phone ?? "";
    if (dbPhone != "") {
      state.contact.phone.map((e) {
        if (state.contact.phone.indexOf(e) == index) {
          e = phone;
          print('==data phone' + e);
          emit(state.copyWith(
              index: index, phone: e, status: StateStatusContact.success));
          print('=dât phone' + state.phone);
          // updatePhoneEmail(
          //     phone: phone ?? "", id: state.contact.id, indexPhone: index);
        }
      }).toList();

      // emit(state.copyWith(
      //     contact: state.contact.copyWith(phone: state.contact.phone)));
    }

    String dbEmail = email ?? "";
    if (dbEmail != "") {
      state.contact.email.map((e) {
        if (state.contact.email.indexOf(e) == index) {
          e = email;
          emit(state.copyWith(email: e));
          print('==data emaixl' + state.email);
        }
      }).toList();
    }
    // emit(state.copyWith(contact: state.contact.copyWith(phone: dataa)));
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
    emit(state.copyWith(page: 1));
    if (refresh == true) {
      emit(state.copyWith(
          status: StateStatusContact.loading, contacts: [], page: 1));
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

  Future fetchDetailContacts({int id = 315770, bool refresh = true}) async {
    if (refresh == true) {
      emit(state.copyWith(status: StateStatusContact.loading));
    }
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

  Future createCompany(
      {required String text,
      required String text2,
      String? text3,
      String? text4,
      required int id}) async {
    await contactsRepo
        .createCompany(
            text: text,
            text2: text2,
            text3: text3 ?? "",
            text4: text4 ?? "",
            id: id)
        .then((value) {
      fetchDetailContacts(id: id, refresh: false);
      emit(state.copyWith(
          status: StateStatusContact.actionSuccess, message: "Create success"));
    }).onError((error, stackTrace) {
      emit(state.copyWith(
          status: StateStatusContact.actionFailure, message: "Create failure"));
    });
  }

  Future deleteCompany(int idCompany) async {
    await contactsRepo.deleteCompany(state.contact.id, idCompany).then((value) {
      fetchDetailContacts(id: state.contact.id, refresh: false);
      emit(state.copyWith(
          status: StateStatusContact.actionSuccess, message: "Delete success"));
    }).onError((error, stackTrace) {
      emit(state.copyWith(
          status: StateStatusContact.actionFailure, message: "Delete failure"));
    });
    ;
  }

  void deteleTag() {}

  Future deteleAddress({required int id}) async {
    await contactsRepo
        .deleteAddress(id)
        .then((value) => fetchDetailContacts(id: id, refresh: false));
  }
}
