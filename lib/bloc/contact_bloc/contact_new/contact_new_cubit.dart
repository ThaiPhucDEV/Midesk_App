import 'dart:async';

import 'package:bloc/bloc.dart';
import '../../../model/home/contacts/contacts.dart';
import '../../../network/app_exception.dart';
import '../../../repositories/contacts_repository.dart';
import 'contact_new_state.dart';

class ContactNewCubit extends Cubit<ContactNewState> {
  ContactNewCubit(this.contactsRepo) : super(ContactNewState());
  ContactsRepo contactsRepo;

  //handle logic create contact
  Future createContactCubit({required DataContacts contact}) async {
    try {
      emit(state.copyWith(status: StateNewContact.loading, message: 'loading'));
      await contactsRepo
          .createContactRepo(contact: contact)
          .then((value) => emit(state.copyWith(status: StateNewContact.submited, message: 'submited')));
      //     .onError((AppException error, stackTrace) {
      //   emit(state.copyWith(status: StateNewContact.failure, message: error));
      // });
    } on AppException catch (e) {
      tryCatchError(e);
    }
  }

//try cach error
  void tryCatchError(AppException e) {
    if (e is NoInternet) {
      emit(state.copyWith(status: StateNewContact.noInternet, message: 'NoInternet'));
    } else if (e is TimeOutException) {
      emit(state.copyWith(message: 'TimeOutException', status: StateNewContact.success));
    } else if (e is PageNotFoundException) {
      emit(state.copyWith(status: StateNewContact.appException, message: 'PageNotFoundException'));
    } else if (e is ManyRequestException) {
      emit(state.copyWith(status: StateNewContact.appException, message: 'ManyRequestException'));
    } else if (e is NoPermissionException) {
      emit(state.copyWith(status: StateNewContact.appException, message: 'NoPermission'));
    } else if (e is UnauthorisedException) {
      emit(state.copyWith(status: StateNewContact.appException, message: 'UnauthorisedException'));
    } else if (e is BadRequestException) {
      emit(state.copyWith(status: StateNewContact.appException, message: 'DataExists'));
    }
  }
}
