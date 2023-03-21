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

  get error => null;
  // list contacts
  Future fetchContacts() async {
    emit(state.copyWith(
        status: StateStatusContact.loading, contacts: Contacts.empty()));
    await contactsRepo.fetchContacts().then((value) {
      if (value.data != null) {
        emit(state.copyWith(
            status: StateStatusContact.success, contacts: value));
      }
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
      emit(state.copyWith(contacts: value, status: StateStatusContact.success));
    }).onError((String error, stackTrace) {
      emit(state.copyWith(status: StateStatusContact.failure, message: error));
    });
  }
}
