import 'dart:async';

import 'package:bloc/bloc.dart';
import '../../../model/home/contacts/contacts.dart';
import '../../../network/app_exception.dart';
import '../../../respository/contacts_repository.dart';
import 'contact_new_state.dart';

class ContactNewCubit extends Cubit<ContactNewState> {
  ContactNewCubit(this.contactsRepo) : super(ContactNewState());
  ContactsRepo contactsRepo;
  //create contact

  Future createContactCubit({required DataContacts contact}) async {
    try {
      emit(state.copyWith(status: StateNewContact.loading));
      await contactsRepo
          .createContactRepo(contact: contact)
          .then((value) => emit(state.copyWith(status: StateNewContact.submited)));
      //     .onError((String error, stackTrace) {
      //   emit(state.copyWith(status: StateNewContact.failure, message: error));
      // });
    } on AppException catch (error) {
      if (error is TimeOutException) {
        emit(state.copyWith(status: StateNewContact.failure, message: 'TimeOutException'));
      } else if (error is ManyRequestException) {
        emit(state.copyWith(status: StateNewContact.failure, message: 'ManyRequestException'));
      } else if (error is BadRequestException) {
        emit(state.copyWith(status: StateNewContact.failure, message: 'DataExists'));
      } else if (error is PageNotFoundException) {
        emit(state.copyWith(status: StateNewContact.failure, message: 'PageNotFoundException'));
      }
    }
  }
}
