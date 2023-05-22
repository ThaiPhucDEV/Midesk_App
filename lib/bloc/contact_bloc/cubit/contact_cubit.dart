import 'package:bloc/bloc.dart';
import 'package:midesk/model/home/contacts/contacts.dart';
import 'package:midesk/network/app_exception.dart';
import 'package:midesk/respository/contacts_repository.dart';

import '../../../libs/src/ua.dart';
import '../../../model/home/contacts/contact.dart';
import '../../../model/home/contacts/contacts.dart';
import '../../../utils/app_string.dart';

part 'contact_state.dart';

class ContactsCubit extends Cubit<ContactsState> {
  ContactsCubit(this.contactsRepo) : super(ContactsState());
  late ContactsRepo contactsRepo;

  // list contacts
  loadMoreContacts() async {
    emit(state.copyWith(canLoadmore: true));
    if (state.canLoadmore == false) {
      return;
    }
    emit(state.copyWith(page: state.page + 1));

    await contactsRepo.fetchContacts(page: state.page).then((value) {
      var data2 = value['data']['data'] != null
          ? (value['data']['data'] as List)
              .map((e) => DataContacts.fromJson(e))
              .toList()
          : [];
      int lengthTotal = value['data']['total'];
      int lengthTo = value['data']['to'];
      emit(
        state.copyWith(
            status: StateStatusContact.success,
            contacts: [...state.contacts, ...data2],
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
    emit(state.copyWith(isEdit: !state.isEdit));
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

  //create contact
  Future createContactCubit({required DataContacts contact}) async {
    await contactsRepo
        .createContactRepo(contact: contact)
        .then((value) =>
            emit(state.copyWith(status: StateStatusContact.submited)))
        .onError((String error, stackTrace) {
      emit(state.copyWith(status: StateStatusContact.failure, message: error));
    });
  }

  Future fetchDetailContacts({int id = 315770}) async {
    emit(state.copyWith(status: StateStatusContact.loading));
    await contactsRepo.fetchDetailContact(id).then((value) {
      emit(state.copyWith(status: StateStatusContact.success, contact: value));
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
}
