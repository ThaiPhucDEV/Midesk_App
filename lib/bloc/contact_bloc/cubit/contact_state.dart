part of 'contact_cubit.dart';

enum StateStatusContact {
  init,
  loading,
  success,
  failure,
  submited,
  loadingSearch,
  actionSuccess,
  actionFailure
}

class ContactsState {
  final StateStatusContact status;
  final int index;
  final String phone;
  final String email;
  final String message;
  final List<DataContacts> contacts;
  final Contact contact;
  final List<Group> group;
  final int page;
  final bool canLoadmore;
  final bool isEdit;
  final List<Relationship> relationships;
  final List<dynamic> owners;
  final List<Tags> tags;
  final List<GetCustomer> initCompany;

  const ContactsState(
      {this.status = StateStatusContact.init,
      this.initCompany = const [],
      this.email = '',
      this.message = '',
      this.isEdit = false,
      this.page = 1,
      this.phone = '',
      this.index = -1,
      this.tags = const [],
      this.group = const [],
      this.owners = const [],
      this.relationships = const [],
      this.canLoadmore = true,
      this.contact = const Contact.empty(),
      this.contacts = const []});

  ContactsState copyWith(
      {StateStatusContact? status,
      String? message,
      String? email,
      List<GetCustomer>? initCompany,
      List<DataContacts>? contacts,
      bool? canLoadmore,
      List<dynamic>? owners,
      List<Tags>? tags,
      List<Group>? group,
      String? phone,
      int? index,
      int? page,
      List<Relationship>? relationships,
      bool? isEdit,
      Contact? contact}) {
    return ContactsState(
        status: status ?? this.status,
        email: email ?? this.email,
        index: index ?? this.index,
        initCompany: initCompany ?? this.initCompany,
        canLoadmore: canLoadmore ?? this.canLoadmore,
        page: page ?? this.page,
        tags: tags ?? this.tags,
        group: group ?? this.group,
        phone: phone ?? this.phone,
        owners: owners ?? this.owners,
        relationships: relationships ?? this.relationships,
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
