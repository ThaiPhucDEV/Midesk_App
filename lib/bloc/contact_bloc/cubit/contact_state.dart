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

  const ContactsState(
      {this.status = StateStatus.init,
      this.message = '',
      this.contacts = const Contacts.emprty()});

  ContactsState copyWith({
    StateStatus? status,
    String? message,
    Contacts? contacts,
  }) {
    return ContactsState(
      status: status ?? this.status,
      message: message ?? this.message,
      contacts: contacts ?? this.contacts,
    );
  }
}
