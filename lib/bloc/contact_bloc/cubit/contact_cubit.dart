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
    }).onError((AppException error, stackTrace) {
      if (error.errorCode == 429) {
        emit(state.copyWith(
            status: StateStatusContact.failure,
            message: 'Quá nhiều yêu cầu gửi đến server' +
                error.errorCode.toString()));
      }
      if (error.errorCode == 404 || error.errorCode == 403) {
        emit(state.copyWith(
            status: StateStatusContact.failure,
            message: 'Page Not Found\t' + error.errorCode.toString()));
      }
    }).onError((error, stackTrace) {
      emit(state.copyWith(
          status: StateStatusContact.failure,
          message: AppString.textInternetFail));
    });
  }

  //create contact
  Future createContactCubit({required DataContacts contact}) async {
    await contactsRepo
        .createContactRepo(contact: contact)
        .then((value) =>
            emit(state.copyWith(status: StateStatusContact.submited)))
        .onError((BadRequestException error, stackTrace) {
      if (error.errorCode == 422) {
        emit(state.copyWith(
            status: StateStatusContact.failure, message: 'Error code : 422'));
      }
      if (error.errorCode == 400) {
        emit(state.copyWith(
            status: StateStatusContact.failure, message: 'Error code : 400'));
      }
    });
  }

  Future fetchDetailContacts({int id = 315770}) async {
    emit(state.copyWith(status: StateStatusContact.loading));
    await contactsRepo.fetchDetailContact(id).then((value) {
      emit(state.copyWith(status: StateStatusContact.success, contact: value));
    });
  }

  Future searchContactsCubit({required String data}) async {
    emit(state.copyWith(status: StateStatusContact.loadingSearch));
    await contactsRepo.searchContactsRepo(data).then((value) {
      emit(state.copyWith(contacts: value, status: StateStatusContact.success));
    }).onError((error, stackTrace) {
      emit(state.copyWith(
          status: StateStatusContact.failure,
          message: AppString.textSearchFailNameContact));
    });
  }
}
