import 'package:bloc/bloc.dart';
import 'package:flutter/widgets.dart';

import '../../../model/home/contacts/contacts.dart';
import '../../../respository/contacts_repository.dart';
import 'contact_new_state.dart';

class ContactNewCubit extends Cubit<ContactNewState> {
  ContactNewCubit(this.contactsRepo) : super(ContactNewState());
  ContactsRepo contactsRepo;
  //create contact
  Future createContactCubit({required DataContacts contact}) async {
    emit(state.copyWith(status: StateNewContact.loading));
    await contactsRepo
        .createContactRepo(contact: contact)
        .then((value) => emit(state.copyWith(status: StateNewContact.submited)))
        .onError((String error, stackTrace) {
      emit(state.copyWith(status: StateNewContact.failure, message: error));
    });
  }
}
