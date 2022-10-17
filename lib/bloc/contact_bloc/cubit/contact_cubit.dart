import 'package:bloc/bloc.dart';
import 'package:midesk/model/home/contacts/contacts.dart';
import 'package:midesk/respository/contacts_repository.dart';

import '../../../libs/src/ua.dart';
import '../../../model/home/contacts/contact.dart';
import '../../../model/home/contacts/contacts.dart';

part 'contact_state.dart';

class ContactsCubit extends Cubit<ContactsState> {
  ContactsCubit(this.contactsRepo) : super(ContactsState());
  late ContactsRepo contactsRepo;
  // list contacts
  Future fetchContacts() async {
    emit(state.copyWith(
        status: StateStatus.loading, contacts: Contacts.emprty()));
    var rs = await contactsRepo.fetchContacts();
    if (rs.data != null) {
      emit(state.copyWith(status: StateStatus.success, contacts: rs));
    }
  }

  Future fetchDetailContacts({int id = 315770}) async {
    try {
      emit(state.copyWith(status: StateStatus.loading));
      await contactsRepo.fetchDetailContact(id).then((value) {
        emit(state.copyWith(status: StateStatus.success, contact: value));
      });
    } on Exception catch (e) {
      Future.error(e.toString());
    }
  }
}
