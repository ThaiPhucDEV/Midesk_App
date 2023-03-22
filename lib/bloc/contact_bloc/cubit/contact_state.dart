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
  final Contacts contacts;
  final Contact contact;

  const ContactsState(
      {this.status = StateStatusContact.init,
      this.message = '',
      this.contact = const Contact.empty(),
      this.contacts = const Contacts.empty()});

  ContactsState copyWith(
      {StateStatusContact? status,
      String? message,
      Contacts? contacts,
      Contact? contact}) {
    return ContactsState(
        status: status ?? this.status,
        message: message ?? this.message,
        contact: contact ?? this.contact,
        contacts: contacts ?? this.contacts);
  }

  @override
  String toString() {
    return 'ContactsState(status: $status, message: $message, contacts: $contacts, contact: $contact)';
  }
}
