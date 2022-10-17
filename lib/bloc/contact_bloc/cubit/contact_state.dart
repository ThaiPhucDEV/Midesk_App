part of 'contact_cubit.dart';

enum StateStatus {
  init,
  loading,
  success,
  failure,
}

class ContactsState {
  final StateStatus status;
  final String message;
  final Contacts contacts;
  final Contact contact;

  const ContactsState(
      {this.status = StateStatus.init,
      this.message = '',
      this.contact = const Contact.empty(),
      this.contacts = const Contacts.emprty()});

  ContactsState copyWith(
      {StateStatus? status,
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
