part of 'contact_cubit.dart';

enum StateStatusContact {
  init,
  loading,
  success,
  failure,
  submited,
  loadingSearch
}

class ContactsState {
  final StateStatusContact status;
  final String message;
  final List<DataContacts> contacts;
  final Contact contact;
  final int page;
  final bool canLoadmore;
  final bool isEdit;

  const ContactsState(
      {this.status = StateStatusContact.init,
      this.message = '',
      this.isEdit = false,
      this.page = 1,
      this.canLoadmore = true,
      this.contact = const Contact.empty(),
      this.contacts = const []});

  ContactsState copyWith(
      {StateStatusContact? status,
      String? message,
      List<DataContacts>? contacts,
      bool? canLoadmore,
      int? page,
      bool? isEdit,
      Contact? contact}) {
    return ContactsState(
        status: status ?? this.status,
        canLoadmore: canLoadmore ?? this.canLoadmore,
        page: page ?? this.page,
        isEdit: isEdit ?? this.isEdit,
        message: message ?? this.message,
        contact: contact ?? this.contact,
        contacts: contacts ?? this.contacts);
  }

  @override
  String toString() {
    return 'ContactsState(status: $status, message: $message, contacts: $contacts, contact: $contact)';
  }
}
