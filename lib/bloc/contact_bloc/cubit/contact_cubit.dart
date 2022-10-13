import 'package:bloc/bloc.dart';
import 'package:midesk/model/home/contact/contacts.dart';
import 'package:midesk/respository/contacts_repository.dart';

part 'contact_state.dart';

class ContactsCubit extends Cubit<ContactsState> {
  ContactsCubit(this.customersRepo) : super(ContactsState());
  final CustomersRepo customersRepo;
  Future fetchCustomers() async {
    emit(state.copyWith(
        status: StateStatus.loading, contacts: Contacts.emprty()));
    var rs = await customersRepo.fetchContacts();
    if (rs.data != null) {
      emit(state.copyWith(status: StateStatus.success, contacts: rs));
    }
  }
}
